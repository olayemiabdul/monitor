import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/config/mqtt/mqtt_client_service.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:monitor/core/provider/provider.dart';
import 'package:monitor/core/storage/offline_sync_service.dart';
import 'package:monitor/features/notification/notification_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

class GasMonitorService {
  final Ref _ref;
  final MqttClientService _mqttService;
  final NotificationService _notificationService;
  final OfflineSyncService _offlineSyncService;
  final StreamController<SensorAlert> _alertController =
      StreamController<SensorAlert>.broadcast();
  final List<SensorReading> _recentReadings = [];
  final List<SensorAlert> _activeAlerts = [];

  StreamSubscription? _sensorDataSubscription;
  StreamSubscription? _connectionSubscription;
  Timer? _mockDataTimer;
  final Random _random = Random();

  // Flag to track if monitoring is active
  bool _isMonitoring = false;
  bool _isInitialized = false;

  GasMonitorService(
    this._mqttService,
    this._notificationService,
    this._offlineSyncService,
    this._ref,
  );

  Stream<SensorAlert> get alertStream => _alertController.stream;
  List<SensorReading> get recentReadings => List.unmodifiable(_recentReadings);
  List<SensorAlert> get activeAlerts => List.unmodifiable(_activeAlerts);
  bool get isMonitoring => _isMonitoring;

  Future<void> initialize() async {
    if (_isInitialized) {
      if (kDebugMode) {
        print('🔧 GasMonitorService already initialized, skipping...');
      }
      return;
    }

    if (kDebugMode) {
      print('🔧 Initializing GasMonitorService...');
    }

    // ENSURE notification service is initialized first
    try {
      if (kDebugMode) {
        print('📱 Ensuring notification service is ready...');
      }
      await _notificationService.initialize();

      // Test notification service immediately
      await _notificationService.testNotification();
      if (kDebugMode) {
        print('✅ Notification service confirmed working');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error with notification service: $e');
      }
      // Continue initialization but log the issue
    }

    // Listen to connection state changes
    _connectionSubscription = _mqttService.connectionStateStream.listen((
      connectionState,
    ) {
      if (kDebugMode) {
        print('🔗 MQTT Connection state changed: $connectionState');
      }

      if (connectionState == MqttConnectionState.connected && !_isMonitoring) {
        if (kDebugMode) {
          print('✅ MQTT connected, starting monitoring...');
        }
        _startMonitoring();
      } else if (connectionState != MqttConnectionState.connected &&
          _isMonitoring) {
        if (kDebugMode) {
          print('❌ MQTT disconnected, stopping monitoring...');
        }
        _stopMonitoring();
      }
    });

    // Connect to your Cloud cluster - but don't start monitoring here
    // The monitoring will start automatically when connection state changes
    final connected = await _mqttService.connect(
      brokerHost: 'dd1672f1.ala.eu-central-1.emqxsl.com',
      brokerPort: 8883,
      username: 'olayemiabdul',
      password: '1148717Abdul@',
      useSSL: true,
      useWebSocket: false,
    );

    _isInitialized = true;

    if (connected) {
      if (kDebugMode) {
        print('✅ MQTT connection initiated successfully');
      }
      // Wait a moment for the connection state to stabilize
      await Future.delayed(const Duration(milliseconds: 1000));

      // Check if we're actually connected and start monitoring if needed
      if (_mqttService.connectionState == MqttConnectionState.connected &&
          !_isMonitoring) {
        _startMonitoring();
      }

      // Send initialization complete notification
      try {
        await _notificationService.showNotification(
          title: 'Gas Monitor Ready',
          body: 'System initialized and monitoring sensors.',
        );
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Could not send initialization notification: $e');
        }
      }
    } else {
      if (kDebugMode) {
        print('❌ Failed to connect to Cloud cluster');
      }

      // Send error notification
      try {
        await _notificationService.showNotification(
          title: 'Connection Error',
          body: 'Failed to connect to monitoring system.',
        );
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Could not send error notification: $e');
        }
      }
    }
  }

  void _startMonitoring() {
    if (_isMonitoring) {
      if (kDebugMode) {
        print('🎯 Monitoring already active, skipping...');
      }
      return;
    }

    _isMonitoring = true;
    if (kDebugMode) {
      print('🎯 Starting sensor monitoring...');
    }

    // Listen to sensor data from MQTT
    _sensorDataSubscription = _mqttService.sensorDataStream.listen((
      sensorReading,
    ) {
      if (kDebugMode) {
        print(
          '📊 Received sensor data: ${sensorReading.sensorId} - ${sensorReading.gasLevel}% LEL',
        );
      }
      _processSensorReading(sensorReading);
    });

    // Start publishing mock sensor data for demo
    _startMockDataPublishing();
  }

  void _stopMonitoring() {
    if (!_isMonitoring) return;

    if (kDebugMode) {
      print('🛑 Stopping monitoring...');
    }
    _isMonitoring = false;
    _stopMockDataPublishing();
    _sensorDataSubscription?.cancel();
    _sensorDataSubscription = null;
  }

  void _startMockDataPublishing() {
    _stopMockDataPublishing(); // Stop any existing timer

    if (kDebugMode) {
      print('🚀 Starting mock data publishing...');
    }

    // Publish mock data every 5 seconds
    _mockDataTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _publishMockSensorData();
    });

    // Publish first data after a short delay to ensure connection is stable
    Future.delayed(const Duration(seconds: 2), () {
      _publishMockSensorData();
    });
  }

  void _publishMockSensorData() {
    // Double-check connection state before publishing
    if (_mqttService.connectionState != MqttConnectionState.connected) {
      if (kDebugMode) {
        print(
          '⚠️ MQTT not connected (${_mqttService.connectionState}), skipping mock data publish',
        );
      }
      return;
    }

    // Generate mock data for 3 different sensors
    final sensors = ['sensor_006', 'sensor_005', 'sensor_004'];

    for (String sensorId in sensors) {
      final mockData = _generateMockSensorReading(sensorId);
      final topic = 'sensors/$sensorId/data';
      final payload = jsonEncode(mockData);

      // Add a small delay between publishes to avoid overwhelming the broker
      Future.delayed(Duration(milliseconds: sensors.indexOf(sensorId) * 100), () {
        final success = _mqttService.publishMessage(topic, payload);

        if (success) {
          if (kDebugMode) {
            print(
              '📡 Published mock data for $sensorId: ${mockData['gas_level']}% LEL, ${mockData['temperature']}°C',
            );
          }
        } else {
          if (kDebugMode) {
            print('❌ Failed to publish mock data for $sensorId');
          }
        }
      });
    }
  }

  // Your updated function to generate a valid map
// Fixed _generateMockSensorReading method in GasMonitorService

Map<String, dynamic> _generateMockSensorReading(String sensorId) {
  // Generate realistic gas level (0-100% LEL)
  double baseGasLevel = 5.0 + (_random.nextDouble() * 15.0); // Normal: 5-20%
  
  // Occasionally generate higher levels for testing alerts
  if (_random.nextDouble() < 0.15) { // 15% chance
    baseGasLevel = 40.0 + (_random.nextDouble() * 35.0); // High: 40-75%
  }
  if (_random.nextDouble() < 0.05) { // 5% chance  
    baseGasLevel = 75.0 + (_random.nextDouble() * 20.0); // Critical: 75-95%
  }
  
  // Ensure gas level never exceeds 100% LEL
  final gasLevel = double.parse(math.min(baseGasLevel, 99.9).toStringAsFixed(2));
  
  // Generate realistic temperature (15-45°C normally)
  double temperature = 18.0 + (_random.nextDouble() * 17.0); // 18-35°C
  
  // Higher temperature if gas level is high (safety correlation)
  if (gasLevel > 50) {
    temperature += 10.0 + (_random.nextDouble() * 15.0); // Add 10-25°C
  }
  
  // Cap temperature at reasonable maximum
  temperature = double.parse(math.min(temperature, 85.0).toStringAsFixed(1));

  final humidity = double.parse(
    (40.0 + (_random.nextDouble() * 40.0)).toStringAsFixed(1), // 40-80%
  );
  
  final pressure = double.parse(
    (990.0 + (_random.nextDouble() * 30.0)).toStringAsFixed(1), // 990-1020 hPa
  );

  // Generate realistic coordinates (small variations around base location)
  final baseLatitude = _getSensorLatitude(sensorId);
  final baseLongitude = _getSensorLongitude(sensorId);
  final latitude = double.parse(
    (baseLatitude + (_random.nextDouble() - 0.5) * 0.001).toStringAsFixed(6)
  );
  final longitude = double.parse(
    (baseLongitude + (_random.nextDouble() - 0.5) * 0.001).toStringAsFixed(6)
  );

  return {
    'sensor_id': sensorId,
    'sensor_type': 'gas_detector', // Valid enum value
    'gas_level': gasLevel, // Now properly constrained 0-99.9
    'temperature': temperature, // Realistic temperature
    'humidity': humidity,
    'pressure': pressure,
    'unit': '%LEL',
    'location': _getSensorLocation(sensorId),
    'latitude': latitude,
    'longitude': longitude,
    'timestamp': DateTime.now().toIso8601String(),
    'status': 'online', // Valid enum value from SensorStatus
    'is_calibrated': false,
    'calibration_offset': null,
    'metadata': null,
  };
}

// Updated sensor location mapping
String _getSensorLocation(String sensorId) {
  switch (sensorId) {
    case 'sensor_006':
      return 'Production Area F';
    case 'sensor_005':
      return 'Loading Bay E';
    case 'sensor_004':
      return 'Storage Tank D';
    default:
      return 'Unknown Location';
  }
}

// Updated coordinate methods for your actual sensor IDs
double _getSensorLatitude(String sensorId) {
  switch (sensorId) {
    case 'sensor_006':
      return 40.7128; // Base coordinates
    case 'sensor_005':
      return 40.7148; 
    case 'sensor_004':
      return 40.7108;
    default:
      return 40.7128;
  }
}

double _getSensorLongitude(String sensorId) {
  switch (sensorId) {
    case 'sensor_006':
      return -74.0060;
    case 'sensor_005':
      return -74.0080;
    case 'sensor_004':
      return -74.0040;
    default:
      return -74.0060;
  }
}
  // Replace the _processSensorReading method in your GasMonitorService

Future _processSensorReading(SensorReading reading) async {
    if (kDebugMode) {
      print(
        '🔍 Processing sensor reading: ${reading.sensorId} - ${reading.gasLevel}% LEL',
      );
    }

    // Add to recent readings
    _recentReadings.add(reading);
    if (_recentReadings.length > 100) {
      _recentReadings.removeAt(0);
    }

    if (kDebugMode) {
      print('📦 Handing off sensor data to offline sync service...');
    }

    // Convert reading to JSON and ensure all required fields are present
    final sensorData = reading.toJson();

    // Add user ID if available
   await _addUserIdToSensorData(sensorData, _ref);

    // The sync service will handle the asynchronous nature of storage and API calls
    _offlineSyncService.saveSensorData(sensorData);

    // Check for alert conditions
    _checkAlertConditions(reading);
  }

  // Helper method to add user ID to sensor data
Future _addUserIdToSensorData(Map<String, dynamic> sensorData, Ref ref) async {
    try {
      final secureStorage = ref?.read(secureStorageProvider);
      final userId = await secureStorage?.getUserId();
      if (userId != null) {
        sensorData['user_id'] = userId;
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Could not add user ID to sensor data: $e');
      }
    }
  }

  void _checkAlertConditions(SensorReading reading) {
    AlertPriority? alertPriority;
    String message = '';
    AlertType alertType = AlertType.batteryLow; // Default alert type
    double triggerValue = 0.0;
    double thresholdValue = 0.0;

    // Gas level thresholds
    if (reading.gasLevel > 90) {
      alertPriority = AlertPriority.emergency;
      message =
          'EMERGENCY: Critical gas leak detected - ${reading.gasLevel.toStringAsFixed(1)}% LEL';
      alertType = AlertType.maintenanceRequired;
      triggerValue = reading.gasLevel;
      thresholdValue = 90.0;
    } else if (reading.gasLevel > 75) {
      alertPriority = AlertPriority.critical;
      message =
          'CRITICAL: High gas level detected - ${reading.gasLevel.toStringAsFixed(1)}% LEL';
      alertType = AlertType.sensorOffline;
      triggerValue = reading.gasLevel;
      thresholdValue = 75.0;
    } else if (reading.gasLevel > 50) {
      alertPriority = AlertPriority.high;
      message =
          'WARNING: Elevated gas level - ${reading.gasLevel.toStringAsFixed(1)}% LEL';
      alertType = AlertType.thresholdExceeded;
      triggerValue = reading.gasLevel;
      thresholdValue = 50.0;
    }

    // Temperature thresholds
    if (reading.temperature != null) {
      if (reading.temperature! > 80) {
        if (alertPriority == null ||
            alertPriority.index < AlertPriority.critical.index) {
          alertPriority = AlertPriority.critical;
          message =
              'CRITICAL: High temperature detected - ${reading.temperature}°C';
          alertType = AlertType.emergencyStop;
          triggerValue = reading.temperature!;
          thresholdValue = 80.0;
        }
      } else if (reading.temperature! > 60) {
        if (alertPriority == null ||
            alertPriority.index < AlertPriority.high.index) {
          alertPriority = AlertPriority.high;
          message = 'WARNING: Elevated temperature - ${reading.temperature}°C';
          alertType = AlertType.values.last;
          triggerValue = reading.temperature!;
          thresholdValue = 60.0;
        }
      }
    }

    if (alertPriority != null) {
      if (kDebugMode) {
        print('🚨 Alert triggered: $message');
      }
      _triggerAlert(
        reading,
        SensorConfiguration(
          sensorId: reading.sensorId,
          name: 'Gas Sensor ${reading.sensorId}',
          type: SensorType.gasDetector,
          location: reading.location ?? 'Unknown',
          thresholds: {
            'gas_level': ThresholdConfig(
              warningMin: 50,
              warningMax: 75,
              criticalMin: 75,
              criticalMax: 100,
            ),
            'temperature': ThresholdConfig(
              warningMin: 60,
              warningMax: 80,
              criticalMin: 80,
              criticalMax: 100,
            ),
          },
          latitude: reading.latitude ?? 0.0,
          longitude: reading.longitude ?? 0.0,
          isActive: true,
          lastCalibration: DateTime.now(),
        ),
        alertPriority,
        message,
        alertType,
        triggerValue, // Pass the correct trigger value
        thresholdValue, // Pass the correct threshold value
      );
    }
  }

  void _triggerAlert(
    SensorReading reading,
    SensorConfiguration config,
    AlertPriority priority,
    String message,
    AlertType type,
    double triggerValue,
    double thresholdValue,
  ) {
    if (kDebugMode) {
      print('🚨 TRIGGERING ALERT: $message');
    }
    if (kDebugMode) {
      print('🚨 Priority: ${priority.name}');
    }
    if (kDebugMode) {
      print('🚨 Sensor: ${reading.sensorId}');
    }
    if (kDebugMode) {
      print('🚨 Trigger Value: $triggerValue');
    }

    final alert = SensorAlert(
      id: 'alert_${DateTime.now().millisecondsSinceEpoch}',
      sensorId: reading.sensorId,
      sensorName: config.name,
      type: type,
      priority: priority,
      message: message,
      triggerValue: triggerValue,
      thresholdValue: thresholdValue,
      unit: reading.unit,
      timestamp: DateTime.now(),
      status: AlertStatus.active,
    );

    // Add to active alerts (keep latest at top)
    _activeAlerts.insert(0, alert);

    // Limit active alerts to prevent memory issues
    if (_activeAlerts.length > 50) {
      _activeAlerts.removeRange(50, _activeAlerts.length);
    }

    // Add to stream
    _alertController.add(alert);

    // Enhanced notification sending with retry logic
    _sendNotificationWithRetry(alert, priority, message);

    // Publish alert via MQTT only if connected
    if (_mqttService.connectionState == MqttConnectionState.connected) {
      _mqttService.publishMessage(
        'alerts/${alert.sensorId}',
        jsonEncode({
          'alert_id': alert.id,
          'sensor_id': alert.sensorId,
          'priority': priority.name,
          'message': message,
          'trigger_value': triggerValue,
          'threshold_value': thresholdValue,
          'timestamp': alert.timestamp.toIso8601String(),
          'status': 'active',
        }),
      );
      if (kDebugMode) {
        print('📡 Alert published to MQTT');
      }
    } else {
      if (kDebugMode) {
        print('⚠️ Could not publish alert to MQTT - not connected');
      }
    }

    if (kDebugMode) {
      print('✅ Alert processing completed');
    }
  }

  Future<void> _sendNotificationWithRetry(
    SensorAlert alert,
    AlertPriority priority,
    String message,
  ) async {
    if (kDebugMode) {
      print('📱 Attempting to send notification...');
    }

    try {
      // First attempt
      await _notificationService.showAlert(
        title: '🚨 ${priority.name.toUpperCase()} ALERT',
        body: message,
        priority: priority,
        data: {
          'alert_id': alert.id,
          'sensor_id': alert.sensorId,
          'priority': priority.name,
          'timestamp': alert.timestamp.toIso8601String(),
        },
      );
      if (kDebugMode) {
        print('✅ Notification sent successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ First notification attempt failed: $e');
      }

      // Retry after a short delay
      try {
        await Future.delayed(const Duration(milliseconds: 500));
        await _notificationService.showNotification(
          title: '🚨 ALERT: ${alert.sensorName}',
          body: message,
          data: {'alert_id': alert.id, 'sensor_id': alert.sensorId},
        );
        if (kDebugMode) {
          print('✅ Retry notification sent successfully');
        }
      } catch (retryError) {
        if (kDebugMode) {
          print('❌ Retry notification also failed: $retryError');
        }

        // Final attempt with test notification
        try {
          await _notificationService.testNotification();
          if (kDebugMode) {
            print('🧪 Test notification sent as fallback');
          }
        } catch (testError) {
          if (kDebugMode) {
            print('❌ Even test notification failed: $testError');
          }
        }
      }
    }
  }

  void _stopMockDataPublishing() {
    _mockDataTimer?.cancel();
    _mockDataTimer = null;
    if (_isMonitoring) {
      if (kDebugMode) {
        print('🛑 Stopped mock data publishing');
      }
    }
  }

  // Public method to manually trigger test data
  void publishTestData() {
    if (kDebugMode) {
      print('🧪 Publishing test data manually...');
    }
    if (_mqttService.connectionState == MqttConnectionState.connected) {
      _publishMockSensorData();
    } else {
      if (kDebugMode) {
        print('⚠️ Cannot publish test data - MQTT not connected');
      }
    }
  }

  // Method to acknowledge an alert
  bool acknowledgeAlert(String alertId, String userId) {
    final alertIndex = _activeAlerts.indexWhere((alert) => alert.id == alertId);
    if (alertIndex != -1) {
      // Create updated alert with acknowledged status
      final updatedAlert = SensorAlert(
        id: _activeAlerts[alertIndex].id,
        sensorId: _activeAlerts[alertIndex].sensorId,
        sensorName: _activeAlerts[alertIndex].sensorName,
        type: _activeAlerts[alertIndex].type,
        priority: _activeAlerts[alertIndex].priority,
        message: _activeAlerts[alertIndex].message,
        triggerValue: _activeAlerts[alertIndex].triggerValue,
        thresholdValue: _activeAlerts[alertIndex].thresholdValue,
        unit: _activeAlerts[alertIndex].unit,
        timestamp: _activeAlerts[alertIndex].timestamp,
        status: AlertStatus.acknowledged,
      );

      _activeAlerts[alertIndex] = updatedAlert;

      // Publish acknowledgment via MQTT only if connected
      if (_mqttService.connectionState == MqttConnectionState.connected) {
        return _mqttService.acknowledgAlert(alertId, userId);
      }
    }
    return false;
  }

  // Stop monitoring
  void stopMonitoring() {
    _stopMonitoring();
  }

  void dispose() {
    if (kDebugMode) {
      print('🗑️ Disposing GasMonitorService...');
    }
    _stopMockDataPublishing();
    _sensorDataSubscription?.cancel();
    _connectionSubscription?.cancel();
    _alertController.close();
    _isInitialized = false;
  }
}

extension GasMonitorServiceExtension on GasMonitorService {
  // Add this getter to expose the MQTT sensor data stream
  Stream<SensorReading> get sensorDataStream {
    // You'll need to add this stream to your MqttClientService
    return _mqttService.sensorDataStream;
  }
}

@riverpod
GasMonitorService gasMonitorService(Ref ref) {
  final mqttService = ref.watch(mqttClientServiceProvider);
  final notificationService = ref.watch(notificationServiceProvider);
  final offlineSyncService = ref.watch(offlineSyncServiceProvider);

  final service = GasMonitorService(
    mqttService,
    notificationService,
    offlineSyncService,
    ref,
  );

  ref.onDispose(() {
    service.dispose();
  });

  return service;
}
