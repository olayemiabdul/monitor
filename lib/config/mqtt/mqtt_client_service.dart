import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:mqtt_client/mqtt_client.dart' as mqtt_client;
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/network/network_model/sensor_model.dart';

part 'mqtt_client_service.g.dart';

/// Enum to represent the MQTT connection state
/// This helps in managing the connection lifecycle and UI updates.
enum MqttConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
  faulted,
}

class MqttClientService {
  MqttServerClient? _client;
  final StreamController<SensorReading> _sensorDataController =
      StreamController<SensorReading>.broadcast();
  final StreamController<MqttConnectionState> _connectionStateController =
      StreamController<MqttConnectionState>.broadcast();

  MqttConnectionState _currentState = MqttConnectionState.disconnected;
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;

  // Configuration
  static String clientId =
      'gas_monitor_app_${DateTime.now().millisecondsSinceEpoch}';
  static const int _keepAlivePeriod = 60;
  static const int _reconnectDelay = 5; // seconds
  static const int _heartbeatInterval = 30; // seconds

  // Topic patterns
  static const String _sensorDataTopic = 'sensors/+/data';
  static const String _sensorStatusTopic = 'sensors/+/status';
  static const String _alertTopic = 'alerts/+';
  static const String _systemTopic = 'system/+';
  static const String _heartbeatTopic = 'heartbeat';

  Stream<SensorReading> get sensorDataStream => _sensorDataController.stream;
  Stream<MqttConnectionState> get connectionStateStream =>
      _connectionStateController.stream;
  MqttConnectionState get connectionState => _currentState;

  Future<bool> connect({
    required String brokerHost,
    required int brokerPort,
    String? username,
    String? password,
    bool useSSL = false,
    bool useWebSocket = false,
    int timeoutSeconds = 15,
  }) async {
    if (_currentState == MqttConnectionState.connected) {
      print('✅ Already connected to MQTT broker');
      return true;
    }

    _updateConnectionState(MqttConnectionState.connecting);
    print('🔄 Connecting to MQTT broker: $brokerHost:$brokerPort (SSL: $useSSL)');

    try {
      // Clean up any existing client
      if (_client != null) {
        try {
          _client!.disconnect();
        } catch (e) {
          print('⚠️ Error disconnecting existing client: $e');
        }
        _client = null;
      }

      // Initialize MQTT client
      _client = MqttServerClient(brokerHost, clientId);
      _client!.port = brokerPort;
      _client!.keepAlivePeriod = _keepAlivePeriod;
      _client!.autoReconnect = false;
      _client!.logging(on: true);
      _client!.useWebSocket = useWebSocket;

      // Set connection timeout (longer for SSL)
      _client!.connectTimeoutPeriod = timeoutSeconds * 1000;

      // Configure SSL/TLS for secure connection
      if (useSSL) {
        _client!.secure = true;

        try {
          final context = SecurityContext(withTrustedRoots: false);
          final certBytes = await rootBundle.load('assets/certs/emqx-ca.crt');
          context.setTrustedCertificatesBytes(certBytes.buffer.asUint8List());
          _client!.securityContext = context;
          print('🔐 SSL context configured');
        } catch (e) {
          print('⚠️ SSL certificate setup failed: $e, using default context');
          _client!.securityContext = SecurityContext.defaultContext;
        }
      }

      // Set up connection message with proper configuration
      final connMessage = mqtt_client.MqttConnectMessage()
          .withClientIdentifier(clientId)
          .withWillTopic('clients/$clientId/status')
          .withWillMessage('offline')
          .withWillRetain()
          .withWillQos(mqtt_client.MqttQos.atLeastOnce)
          .startClean();

      connMessage.keepAliveFor(_keepAlivePeriod);
      if (username != null && password != null) {
        connMessage.authenticateAs(username, password);
        print('🔑 Credentials configured');
      }

      _client!.connectionMessage = connMessage;

      // Set up event handlers BEFORE connecting
      _client!.onConnected = _onConnected;
      _client!.onDisconnected = _onDisconnected;
      _client!.onAutoReconnect = _onAutoReconnect;
      _client!.onAutoReconnected = _onAutoReconnected;

      // Attempt connection
      print('🚀 Attempting MQTT connection...');
      await _client!.connect();

      // Wait longer for connection to stabilize
      await Future.delayed(const Duration(milliseconds: 1500));

      // FIXED: More robust connection checking
      return _validateConnection();

    } catch (e) {
      print('❌ MQTT Connection Error: $e');
      print('Stack trace: ${StackTrace.current}');
      _updateConnectionState(MqttConnectionState.faulted);
      _scheduleReconnect();
      return false;
    }
  }

  bool _validateConnection() {
    try {
      // Check if client exists
      if (_client == null) {
        print('❌ MQTT client is null');
        return false;
      }

      // Get connection status
      final connectionStatus = _client!.connectionStatus;
      if (connectionStatus == null) {
        print('❌ MQTT connection status is null');
        return false;
      }

      final state = connectionStatus.state;
      final returnCode = connectionStatus.returnCode;

      print('📊 Connection validation:');
      print('   State: $state');
      print('   Return Code: $returnCode');
      print('   Disconnection Origin: ${connectionStatus.disconnectionOrigin}');

      // FIXED: Use the correct enum types for comparison
      // The mqtt_client library uses its own enum types
      final isStateConnected = state == mqtt_client.MqttConnectionState.connected;
      final isReturnCodeAccepted = returnCode == mqtt_client.MqttConnectReturnCode.connectionAccepted;

      print('📊 Detailed validation:');
      print('   State check: $isStateConnected (state: $state)');
      print('   Return code check: $isReturnCodeAccepted (code: $returnCode)');

      final isConnected = isStateConnected && isReturnCodeAccepted;

      if (isConnected) {
        print('✅ MQTT connection validation successful');
        _setupSubscriptions();
        _startHeartbeat();
        _updateConnectionState(MqttConnectionState.connected);
        
        // Publish online status after a short delay
        Future.delayed(const Duration(milliseconds: 500), () {
          _publishOnlineStatus();
        });
        
        return true;
      } else {
        print('❌ MQTT connection validation failed');
        print('   State connected: $isStateConnected');
        print('   Return code accepted: $isReturnCodeAccepted');
        _updateConnectionState(MqttConnectionState.faulted);
        return false;
      }
    } catch (e) {
      print('❌ Error during connection validation: $e');
      _updateConnectionState(MqttConnectionState.faulted);
      return false;
    }
  }

  void _publishOnlineStatus() {
    try {
      final onlineMessage = jsonEncode({
        'client_id': clientId,
        'status': 'online',
        'timestamp': DateTime.now().toIso8601String(),
      });
      
      final success = publishMessage('clients/$clientId/status', onlineMessage, retain: true);
      if (success) {
        print('📡 Published online status');
      } else {
        print('⚠️ Failed to publish online status');
      }
    } catch (e) {
      print('⚠️ Error publishing online status: $e');
    }
  }

  void _processMessage(String topic, Map<String, dynamic> data) {
    if (topic.startsWith('sensors/') && topic.endsWith('/data')) {
      // Extract sensor ID from the topic
      final sensorId = topic.split('/')[1];

      try {
        // Create a SensorReading object from the MQTT payload data
        final sensorReading = SensorReading.fromMqttPayload(sensorId, data);
        // Add the new reading to the stream controller
        _sensorDataController.add(sensorReading);
        print('✅ Processed sensor data for $sensorId: ${sensorReading.gasLevel}% LEL');
      } catch (e) {
        print('❌ Error parsing sensor reading from topic $topic: $e');
      }
    } else if (topic.startsWith('sensors/') && topic.endsWith('/status')) {
      // Handle sensor status updates (e.g., online/offline)
      final sensorId = topic.split('/')[1];
      print('⚙️ Sensor $sensorId status update: $data');
    } else if (topic.startsWith('alerts/')) {
      // Handle alert messages
      _handleAlert(data);
      print('🚨 Alert received: $data');
    } else if (topic.startsWith('system/')) {
      // Handle system messages
      _handleSystemMessage(data);
      print('ℹ️ System message: $data');
    }
  }

  void _setupSubscriptions() {
    if (_client == null || _client!.connectionStatus?.state != mqtt_client.MqttConnectionState.connected) {
      print('❌ Cannot setup subscriptions - not connected');
      return;
    }

    try {
      // Subscribe to sensor data topics
      _client!.subscribe(_sensorDataTopic, mqtt_client.MqttQos.atLeastOnce);
      _client!.subscribe(_sensorStatusTopic, mqtt_client.MqttQos.atLeastOnce);
      _client!.subscribe(_alertTopic, mqtt_client.MqttQos.atLeastOnce);
      _client!.subscribe(_systemTopic, mqtt_client.MqttQos.atLeastOnce);
      _client!.subscribe('sensors/+/data', mqtt_client.MqttQos.atLeastOnce);

      // Listen to messages
      _client!.updates!.listen(_onMessageReceived);

      print('📬 MQTT: Subscribed to topics successfully');
    } catch (e) {
      print('❌ Error setting up subscriptions: $e');
    }
  }

  void _onMessageReceived(List<mqtt_client.MqttReceivedMessage<mqtt_client.MqttMessage>> messages) {
    for (final message in messages) {
      final topic = message.topic;
      final payload = mqtt_client.MqttPublishPayload.bytesToStringAsString(
        (message.payload as mqtt_client.MqttPublishMessage).payload.message,
      );

      try {
        // Decode the JSON payload
        final data = jsonDecode(payload) as Map<String, dynamic>;
        // Call the processing function
        _processMessage(topic, data);
      } catch (e) {
        print('❌ Error processing MQTT message from topic $topic: $e');
      }
    }
  }

  // void _handleSensorStatus(String sensorId, Map<String, dynamic> data) {
  //   // Process sensor status updates
  //   print('Sensor $sensorId status: $data');
  // }

  void _handleAlert(Map<String, dynamic> data) {
    // Process alert messages
    print('Alert received: $data');
  }

  void _handleSystemMessage(Map<String, dynamic> data) {
    // Process system messages
    print('System message: $data');
  }

  void _onConnected() {
    print('🎉 MQTT: Connected to broker (callback)');
    _cancelReconnectTimer();
    _updateConnectionState(MqttConnectionState.connected);
  }

  void _onDisconnected() {
    print('🔌 MQTT: Disconnected from broker (callback)');
    _stopHeartbeat();
    _updateConnectionState(MqttConnectionState.disconnected);
    _scheduleReconnect();
  }

  void _onAutoReconnect() {
    print('🔄 MQTT: Auto-reconnecting... (callback)');
    _updateConnectionState(MqttConnectionState.connecting);
  }

  void _onAutoReconnected() {
    print('🎉 MQTT: Auto-reconnected (callback)');
    _setupSubscriptions();
    _startHeartbeat();
    _updateConnectionState(MqttConnectionState.connected);
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(
      Duration(seconds: _heartbeatInterval),
      (_) => _sendHeartbeat(),
    );
    print('💓 Heartbeat started');
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    print('💔 Heartbeat stopped');
  }

  void _sendHeartbeat() {
    if (_client?.connectionStatus?.state == mqtt_client.MqttConnectionState.connected) {
      final heartbeatData = {
        'timestamp': DateTime.now().toIso8601String(),
        'client_id': clientId,
        'status': 'alive',
      };
      publishMessage(_heartbeatTopic, jsonEncode(heartbeatData));
    }
  }

  void _scheduleReconnect() {
    _cancelReconnectTimer();
    _reconnectTimer = Timer(Duration(seconds: _reconnectDelay), () {
      if (_currentState != MqttConnectionState.connected) {
        print('🔄 MQTT: Attempting to reconnect...');
        // You would typically call connect() here with stored credentials
      }
    });
  }

  void _cancelReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  void _updateConnectionState(MqttConnectionState state) {
    if (_currentState != state) {
      final oldState = _currentState;
      _currentState = state;
      _connectionStateController.add(state);
      print('🔄 Connection state: $oldState → $state');
    }
  }

  bool publishMessage(
    String topic,
    String message, {
    bool retain = false,
    mqtt_client.MqttQos qos = mqtt_client.MqttQos.atLeastOnce,
  }) {
    // Enhanced connection checking
    if (_client == null) {
      print('❌ MQTT: Cannot publish - client is null');
      return false;
    }

    final connectionState = _client!.connectionStatus?.state;
    final internalState = _currentState;

    if (connectionState != mqtt_client.MqttConnectionState.connected || 
        internalState != MqttConnectionState.connected) {
      print('❌ MQTT: Cannot publish - not connected');
      print('   Client state: $connectionState');
      print('   Internal state: $internalState');
      return false;
    }

    try {
      final builder = mqtt_client.MqttClientPayloadBuilder();
      builder.addString(message);

      final pubMessage = _client!.publishMessage(topic, qos, builder.payload!, retain: retain);
      
      if (pubMessage != null) {
        print('📤 MQTT: Published to "$topic" (${message.length} bytes)');
        return true;
      } else {
        print('❌ MQTT: Publish failed - publishMessage returned null');
        return false;
      }
    } catch (e) {
      print('❌ MQTT: Publish error - $e');
      return false;
    }
  }

  // Debug method to check connection state
  void debugConnectionState() {
    print('=== MQTT CONNECTION DEBUG ===');
    print('Client exists: ${_client != null}');
    
    if (_client != null) {
      final status = _client!.connectionStatus;
      print('Connection status: $status');
      if (status != null) {
        print('  State: ${status.state}');
        print('  Return code: ${status.returnCode}');
        print('  Disconnection origin: ${status.disconnectionOrigin}');
      }
    }
    
    print('Internal state: $_currentState');
    print('Client ID: $clientId');
    print('=============================');
  }

  // Test publish method
  Future<void> testPublish() async {
    print('🧪 Starting publish test...');
    debugConnectionState();
    
    await Future.delayed(const Duration(milliseconds: 1000));
    
    final testMessage = jsonEncode({
      'test': true,
      'timestamp': DateTime.now().toIso8601String(),
      'message': 'Connection test'
    });
    
    final success = publishMessage('test/connection', testMessage);
    print('🧪 Test publish result: $success');
  }

  // Emergency stop command
  bool publishEmergencyStop(String reason) {
    final emergencyData = {
      'timestamp': DateTime.now().toIso8601String(),
      'command': 'emergency_stop',
      'reason': reason,
      'issued_by': clientId,
    };

    return publishMessage(
      'commands/emergency_stop',
      jsonEncode(emergencyData),
      qos: mqtt_client.MqttQos.exactlyOnce,
    );
  }

  // Acknowledge alert
  bool acknowledgAlert(String alertId, String userId) {
    final ackData = {
      'alert_id': alertId,
      'acknowledged_by': userId,
      'timestamp': DateTime.now().toIso8601String(),
    };

    return publishMessage('alerts/acknowledge', jsonEncode(ackData));
  }

  Future<void> disconnect() async {
    _updateConnectionState(MqttConnectionState.disconnecting);

    // Publish offline status
    publishMessage('clients/$clientId/status', 'offline', retain: true);

    _stopHeartbeat();
    _cancelReconnectTimer();

    try {
      _client?.disconnect();
    } catch (e) {
      print('⚠️ Error during disconnect: $e');
    }
    
    _updateConnectionState(MqttConnectionState.disconnected);
    print('👋 MQTT disconnected');
  }

  void dispose() {
    print('🗑️ Disposing MQTT service...');
    _sensorDataController.close();
    _connectionStateController.close();
    _stopHeartbeat();
    _cancelReconnectTimer();
    
    try {
      _client?.disconnect();
    } catch (e) {
      print('⚠️ Error during dispose: $e');
    }
  }
}

@riverpod
MqttClientService mqttClientService(Ref ref) {
  final service = MqttClientService();

  ref.onDispose(() {
    service.dispose();
  });

  return service;
}