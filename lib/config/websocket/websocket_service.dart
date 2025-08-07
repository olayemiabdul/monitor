import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'websocket_service.g.dart';

enum WebSocketConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}

class WebSocketService {
  WebSocket? _socket;
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  
  final StreamController<Map<String, dynamic>> _messageController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<WebSocketConnectionState> _stateController = 
      StreamController<WebSocketConnectionState>.broadcast();
  
  WebSocketConnectionState _currentState = WebSocketConnectionState.disconnected;
  String? _serverUrl;
  Map<String, String>? _headers;
  
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 5;
  static const int _reconnectBaseDelay = 2; // seconds
  static const int _pingInterval = 30; // seconds

  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  Stream<WebSocketConnectionState> get stateStream => _stateController.stream;
  WebSocketConnectionState get connectionState => _currentState;

  Future<bool> connect(String url, {Map<String, String>? headers}) async {
    if (_currentState == WebSocketConnectionState.connected) {
      return true;
    }

    _serverUrl = url;
    _headers = headers;
    _updateState(WebSocketConnectionState.connecting);

    try {
      _socket = await WebSocket.connect(
        url,
        headers: headers,
      );

      _socket!.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDisconnected,
        cancelOnError: false,
      );

      _updateState(WebSocketConnectionState.connected);
      _reconnectAttempts = 0;
      _startPing();
      
      // Send authentication message if needed
      await _authenticate();
      
      return true;
    } catch (e) {
      print('WebSocket connection error: $e');
      _updateState(WebSocketConnectionState.error);
      _scheduleReconnect();
      return false;
    }
  }

  Future<void> _authenticate() async {
    // Send authentication message
    final authMessage = {
      'type': 'auth',
      'timestamp': DateTime.now().toIso8601String(),
      'client_id': 'gas_monitor_app',
    };
    
    _sendMessage(authMessage);
  }

  void _onMessage(dynamic data) {
    try {
      final message = jsonDecode(data as String) as Map<String, dynamic>;
      _handleMessage(message);
      _messageController.add(message);
    } catch (e) {
      print('Error parsing WebSocket message: $e');
    }
  }

  void _handleMessage(Map<String, dynamic> message) {
    final messageType = message['type'] as String?;
    
    switch (messageType) {
      case 'ping':
        _sendPong();
        break;
      case 'pong':
        // Received pong response
        break;
      case 'sensor_data':
        _handleSensorData(message);
        break;
      case 'alert':
        _handleAlert(message);
        break;
      case 'system_status':
        _handleSystemStatus(message);
        break;
      case 'auth_response':
        _handleAuthResponse(message);
        break;
      default:
        print('Unknown message type: $messageType');
    }
  }

  void _handleSensorData(Map<String, dynamic> message) {
    // Process sensor data from WebSocket
    print('Received sensor data: ${message['data']}');
  }

  void _handleAlert(Map<String, dynamic> message) {
    // Process alert from WebSocket
    print('Received alert: ${message['alert']}');
  }

  void _handleSystemStatus(Map<String, dynamic> message) {
    // Process system status update
    print('System status: ${message['status']}');
  }

  void _handleAuthResponse(Map<String, dynamic> message) {
    final success = message['success'] as bool? ?? false;
    if (success) {
      print('WebSocket authentication successful');
      // Subscribe to relevant channels
      _subscribeToChannels();
    } else {
      print('WebSocket authentication failed: ${message['error']}');
    }
  }

  void _subscribeToChannels() {
    // Subscribe to sensor data
    _sendMessage({
      'type': 'subscribe',
      'channels': [
        'sensor_data',
        'alerts',
        'system_status',
        'emergency_notifications',
      ],
    });
  }

  void _onError(error) {
    print('WebSocket error: $error');
    _updateState(WebSocketConnectionState.error);
    _scheduleReconnect();
  }

  void _onDisconnected() {
    print('WebSocket disconnected');
    _stopPing();
    _socket = null;
    _updateState(WebSocketConnectionState.disconnected);
    _scheduleReconnect();
  }

  void _startPing() {
    _stopPing();
    _pingTimer = Timer.periodic(
      Duration(seconds: _pingInterval),
      (_) => _sendPing(),
    );
  }

  void _stopPing() {
    _pingTimer?.cancel();
    _pingTimer = null;
  }

  void _sendPing() {
    if (_currentState == WebSocketConnectionState.connected) {
      _sendMessage({
        'type': 'ping',
        'timestamp': DateTime.now().toIso8601String(),
      });
    }
  }

  void _sendPong() {
    _sendMessage({
      'type': 'pong',
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      print('Max reconnection attempts reached');
      _updateState(WebSocketConnectionState.error);
      return;
    }

    _reconnectTimer?.cancel();
    final delay = _reconnectBaseDelay * (1 << _reconnectAttempts); // Exponential backoff
    
    _reconnectTimer = Timer(Duration(seconds: delay), () async {
      if (_serverUrl != null) {
        _reconnectAttempts++;
        _updateState(WebSocketConnectionState.reconnecting);
        await connect(_serverUrl!, headers: _headers);
      }
    });
  }

  void _updateState(WebSocketConnectionState state) {
    _currentState = state;
    _stateController.add(state);
  }

  bool _sendMessage(Map<String, dynamic> message) {
    if (_socket == null || _currentState != WebSocketConnectionState.connected) {
      print('Cannot send message - WebSocket not connected');
      return false;
    }

    try {
      _socket!.add(jsonEncode(message));
      return true;
    } catch (e) {
      print('Error sending WebSocket message: $e');
      return false;
    }
  }

  // Public methods for sending specific message types
  bool sendSensorCommand(String sensorId, String command, Map<String, dynamic> params) {
    return _sendMessage({
      'type': 'sensor_command',
      'sensor_id': sensorId,
      'command': command,
      'params': params,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  bool acknowledgeAlert(String alertId, String userId) {
    return _sendMessage({
      'type': 'acknowledge_alert',
      'alert_id': alertId,
      'user_id': userId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  bool sendEmergencyStop(String reason, String userId) {
    return _sendMessage({
      'type': 'emergency_stop',
      'reason': reason,
      'user_id': userId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  bool requestSensorHistory(String sensorId, DateTime startTime, DateTime endTime) {
    return _sendMessage({
      'type': 'request_history',
      'sensor_id': sensorId,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
    });
  }

  bool updateSensorConfiguration(String sensorId, Map<String, dynamic> config) {
    return _sendMessage({
      'type': 'update_sensor_config',
      'sensor_id': sensorId,
      'config': config,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _stopPing();
    
    if (_socket != null) {
      await _socket!.close();
      _socket = null;
    }
    
    _updateState(WebSocketConnectionState.disconnected);
  }

  void dispose() {
    _messageController.close();
    _stateController.close();
    _reconnectTimer?.cancel();
    _stopPing();
    _socket?.close();
  }
}

@riverpod
WebSocketService webSocketService(Ref ref) {
  final service = WebSocketService();
  
  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
}