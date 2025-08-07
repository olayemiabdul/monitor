import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:monitor/features/alerts/alert_storage.dart';
import 'package:monitor/features/notification/notification_service.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'alert_system_service.g.dart';

class AlertSystemService {
  final NotificationService _notificationService;
  final AlertStorage _alertStorage;
  
  
  final StreamController<SensorAlert> _alertController = StreamController<SensorAlert>.broadcast();
  final StreamController<List<SensorAlert>> _activeAlertsController = StreamController<List<SensorAlert>>.broadcast();
  
  final Map<String, SensorConfiguration> _sensorConfigs = {};
  final Map<String, SensorAlert> _activeAlerts = {};
  final Map<String, Timer> _escalationTimers = {};
  
  // Alert processing settings
  static const Duration _processingInterval = Duration(seconds: 5);
  static const Duration _escalationDelay = Duration(minutes: 5);
  static const Duration _autoResolveDelay = Duration(minutes: 30);
  
  Timer? _processingTimer;
  bool _isProcessing = false;

  AlertSystemService(this._notificationService, this._alertStorage) {
    _startAlertProcessing();
  }

  Stream<SensorAlert> get alertStream => _alertController.stream;
  Stream<List<SensorAlert>> get activeAlertsStream => _activeAlertsController.stream;
  List<SensorAlert> get activeAlerts => _activeAlerts.values.toList();

  void _startAlertProcessing() {
    _processingTimer = Timer.periodic(_processingInterval, (_) => _processAlerts());
  }

  void updateSensorConfigurations(List<SensorConfiguration> configs) {
    _sensorConfigs.clear();
    for (final config in configs) {
      _sensorConfigs[config.sensorId] = config;
    }
  }

  Future<void> processSensorReading(SensorReading reading) async {
    final config = _sensorConfigs[reading.sensorId];
    if (config == null || !config.alertEnabled) return;

    await _checkThresholds(reading, config);
    await _checkSensorStatus(reading, config);
  }

  Future<void> _checkThresholds(SensorReading reading, SensorConfiguration config) async {
    final thresholds = config.thresholds[reading.sensorType];
    if (thresholds == null || !thresholds.enabled) return;

    AlertPriority? alertPriority;
    String? alertMessage;

    // Check critical thresholds first
    if (reading.gasLevel < thresholds.criticalMin || reading.gasLevel > thresholds.criticalMax) {
      alertPriority = AlertPriority.critical;
      alertMessage = _buildThresholdMessage(reading, thresholds, 'CRITICAL');
    }
    // Check warning thresholds
    else if (reading.gasLevel < thresholds.warningMin || reading.gasLevel > thresholds.warningMax) {
      alertPriority = AlertPriority.medium;
      alertMessage = _buildThresholdMessage(reading, thresholds, 'WARNING');
    }

    if (alertPriority != null && alertMessage != null) {
      await _createAlert(
        sensorId: reading.sensorId,
        sensorName: config.name,
        type: AlertType.thresholdExceeded,
        priority: alertPriority,
        message: alertMessage,
        triggerValue: reading.gasLevel,
        thresholdValue: _getRelevantThreshold(reading.gasLevel, thresholds),
        unit: reading.unit,
        metadata: {
          'sensor_type': reading.sensorType,
          'location': config.location,
          'threshold_type': alertPriority == AlertPriority.critical ? 'critical' : 'warning',
        },
      );
    } else {
      // Value is normal, resolve any existing threshold alerts
      await _resolveAlert(reading.sensorId, AlertType.thresholdExceeded);
    }
  }

  Future<void> _checkSensorStatus(SensorReading reading, SensorConfiguration config) async {
    switch (reading.status) {
      case SensorStatus.offline:
        await _createAlert(
          sensorId: reading.sensorId,
          sensorName: config.name,
          type: AlertType.sensorOffline,
          priority: AlertPriority.high,
          message: 'Sensor ${config.name} has gone offline',
          triggerValue: 0,
          thresholdValue: 0,
          unit: '',
          metadata: {
            'location': config.location,
            'last_seen': reading.timestamp.toIso8601String(),
          },
        );
        break;

      case SensorStatus.error:
        await _createAlert(
          sensorId: reading.sensorId,
          sensorName: config.name,
          type: AlertType.maintenanceRequired,
          priority: AlertPriority.high,
          message: 'Sensor ${config.name} is reporting an error',
          triggerValue: 0,
          thresholdValue: 0,
          unit: '',
          metadata: {
            'location': config.location,
            'error_details': reading.metadata?['error_details'],
          },
        );
        break;

      case SensorStatus.maintenance:
        await _createAlert(
          sensorId: reading.sensorId,
          sensorName: config.name,
          type: AlertType.maintenanceRequired,
          priority: AlertPriority.low,
          message: 'Sensor ${config.name} requires maintenance',
          triggerValue: 0,
          thresholdValue: 0,
          unit: '',
          metadata: {
            'location': config.location,
            'maintenance_type': reading.metadata?['maintenance_type'],
          },
        );
        break;

      case SensorStatus.online:
        // Sensor is back online, resolve offline alerts
        await _resolveAlert(reading.sensorId, AlertType.sensorOffline);
        break;

      default:
        break;
    }

    // Check calibration due
    if (config.nextCalibrationDue != null && 
        DateTime.now().isAfter(config.nextCalibrationDue!)) {
      await _createAlert(
        sensorId: reading.sensorId,
        sensorName: config.name,
        type: AlertType.calibrationDue,
        priority: AlertPriority.medium,
        message: 'Sensor ${config.name} calibration is overdue',
        triggerValue: 0,
        thresholdValue: 0,
        unit: '',
        metadata: {
          'location': config.location,
          'due_date': config.nextCalibrationDue!.toIso8601String(),
          'last_calibration': config.lastCalibration.toIso8601String(),
        },
      );
    }
  }

  String _buildThresholdMessage(SensorReading reading, ThresholdConfig thresholds, String level) {
    final direction = reading.gasLevel > thresholds.warningMax ? 'above' : 'below';
    return '$level: ${reading.sensorType} value ${reading.gasLevel} ${reading.unit} is $direction safe limits';
  }

  double _getRelevantThreshold(double value, ThresholdConfig thresholds) {
    if (value < thresholds.criticalMin) return thresholds.criticalMin;
    if (value > thresholds.criticalMax) return thresholds.criticalMax;
    if (value < thresholds.warningMin) return thresholds.warningMin;
    if (value > thresholds.warningMax) return thresholds.warningMax;
    return 0;
  }

  Future<void> _createAlert({
    required String sensorId,
    required String sensorName,
    required AlertType type,
    required AlertPriority priority,
    required String message,
    required double triggerValue,
    required double thresholdValue,
    required String unit,
    Map<String, dynamic>? metadata,
  }) async {
    final alertKey = '${sensorId}_${type.name}';
    
    // Check if similar alert already exists
    if (_activeAlerts.containsKey(alertKey)) {
      final existingAlert = _activeAlerts[alertKey]!;
      
      // Update existing alert if priority increased
      if (priority.index > existingAlert.priority.index) {
        final updatedAlert = existingAlert.copyWith(
          priority: priority,
          message: message,
          triggerValue: triggerValue,
          thresholdValue: thresholdValue,
          timestamp: DateTime.now(),
          metadata: metadata,
        );
        
        _activeAlerts[alertKey] = updatedAlert;
        await _alertStorage.updateAlert(updatedAlert);
        _alertController.add(updatedAlert);
        _activeAlertsController.add(activeAlerts);
        
        // Send escalated notification
        await _sendNotification(updatedAlert, isEscalation: true);
      }
      return;
    }

    // Create new alert
    final alert = SensorAlert(
      id: _generateAlertId(),
      sensorId: sensorId,
      sensorName: sensorName,
      type: type,
      priority: priority,
      message: message,
      triggerValue: triggerValue,
      thresholdValue: thresholdValue,
      unit: unit,
      timestamp: DateTime.now(),
      status: AlertStatus.active,
      metadata: metadata,
    );

    _activeAlerts[alertKey] = alert;
    await _alertStorage.saveAlert(alert);
    _alertController.add(alert);
    _activeAlertsController.add(activeAlerts);

    // Send notification
    await _sendNotification(alert);

    // Schedule escalation if critical
    if (priority == AlertPriority.critical || priority == AlertPriority.emergency) {
      _scheduleEscalation(alert);
    }
  }

  Future<void> _resolveAlert(String sensorId, AlertType type) async {
    final alertKey = '${sensorId}_${type.name}';
    final alert = _activeAlerts[alertKey];
    
    if (alert != null) {
      final resolvedAlert = alert.copyWith(
        status: AlertStatus.resolved,
        resolvedAt: DateTime.now(),
        resolvedBy: 'system',
      );

      _activeAlerts.remove(alertKey);
      _escalationTimers[alert.id]?.cancel();
      _escalationTimers.remove(alert.id);

      await _alertStorage.updateAlert(resolvedAlert);
      _activeAlertsController.add(activeAlerts);

      // Send resolution notification for critical alerts
      if (alert.priority == AlertPriority.critical || alert.priority == AlertPriority.emergency) {
        await _sendResolutionNotification(resolvedAlert);
      }
    }
  }

  void _scheduleEscalation(SensorAlert alert) {
    _escalationTimers[alert.id] = Timer(_escalationDelay, () async {
      if (_activeAlerts.containsValue(alert) && alert.status == AlertStatus.active) {
        await _escalateAlert(alert);
      }
    });
  }

  Future<void> _escalateAlert(SensorAlert alert) async {
    final escalatedPriority = alert.priority == AlertPriority.critical 
        ? AlertPriority.emergency 
        : AlertPriority.critical;

    final escalatedAlert = alert.copyWith(
      priority: escalatedPriority,
      message: '[ESCALATED] ${alert.message}',
      timestamp: DateTime.now(),
    );

    final alertKey = '${alert.sensorId}_${alert.type.name}';
    _activeAlerts[alertKey] = escalatedAlert;
    
    await _alertStorage.updateAlert(escalatedAlert);
    _alertController.add(escalatedAlert);
    _activeAlertsController.add(activeAlerts);

    // Send escalation notification
    await _sendNotification(escalatedAlert, isEscalation: true);

    // Schedule another escalation if not at max priority
    if (escalatedPriority != AlertPriority.emergency) {
      _scheduleEscalation(escalatedAlert);
    }
  }

  Future<void> _sendNotification(SensorAlert alert, {bool isEscalation = false}) async {
    final title = isEscalation ? 'ESCALATED ALERT' : _getAlertTitle(alert);
    final body = alert.message;
    
    await _notificationService.showAlert(
      title: title,
      body: body,
      priority: alert.priority,
      data: {
        'alert_id': alert.id,
        'sensor_id': alert.sensorId,
        'alert_type': alert.type.name,
        'priority': alert.priority.name,
        'is_escalation': isEscalation.toString(),
      },
    );
  }

  Future<void> _sendResolutionNotification(SensorAlert alert) async {
    await _notificationService.showNotification(
      title: 'Alert Resolved',
      body: 'Alert for ${alert.sensorName} has been resolved',
      data: {
        'alert_id': alert.id,
        'sensor_id': alert.sensorId,
        'resolved': 'true',
      },
    );
  }

  String _getAlertTitle(SensorAlert alert) {
    switch (alert.priority) {
      case AlertPriority.emergency:
        return '🚨 EMERGENCY ALERT';
      case AlertPriority.critical:
        return '🔴 CRITICAL ALERT';
      case AlertPriority.high:
        return '🟠 HIGH PRIORITY ALERT';
      case AlertPriority.medium:
        return '🟡 ALERT';
      case AlertPriority.low:
        return 'ℹ️ NOTICE';
    }
  }

  Future<void> acknowledgeAlert(String alertId, String userId, String? notes) async {
    final alert = _activeAlerts.values.firstWhere(
      (a) => a.id == alertId,
      orElse: () => throw Exception('Alert not found'),
    );

    final acknowledgedAlert = alert.copyWith(
      status: AlertStatus.acknowledged,
      acknowledgedBy: userId,
      acknowledgedAt: DateTime.now(),
      notes: notes,
    );

    final alertKey = '${alert.sensorId}_${alert.type.name}';
    _activeAlerts[alertKey] = acknowledgedAlert;

    // Cancel escalation timer
    _escalationTimers[alertId]?.cancel();
    _escalationTimers.remove(alertId);

    await _alertStorage.updateAlert(acknowledgedAlert);
    _activeAlertsController.add(activeAlerts);

    // Send acknowledgment notification
    await _notificationService.showNotification(
      title: 'Alert Acknowledged',
      body: 'Alert for ${alert.sensorName} has been acknowledged',
      data: {
        'alert_id': alertId,
        'acknowledged_by': userId,
      },
    );
  }

  Future<List<SensorAlert>> getAlertHistory({
    DateTime? startDate,
    DateTime? endDate,
    AlertStatus? status,
    AlertPriority? priority,
    String? sensorId,
  }) async {
    return _alertStorage.getAlerts(
      startDate: startDate,
      endDate: endDate,
      status: status,
      priority: priority,
      sensorId: sensorId,
    );
  }

  void _processAlerts() {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      // Auto-resolve old acknowledged alerts
      final now = DateTime.now();
      final alertsToResolve = <String>[];

      for (final entry in _activeAlerts.entries) {
        final alert = entry.value;
        
        if (alert.status == AlertStatus.acknowledged && 
            alert.acknowledgedAt != null &&
            now.difference(alert.acknowledgedAt!).compareTo(_autoResolveDelay) > 0) {
          alertsToResolve.add(entry.key);
        }
      }

      for (final key in alertsToResolve) {
        final alert = _activeAlerts[key]!;
        final resolvedAlert = alert.copyWith(
          status: AlertStatus.resolved,
          resolvedAt: now,
          resolvedBy: 'system_auto_resolve',
        );

        _activeAlerts.remove(key);
        _alertStorage.updateAlert(resolvedAlert);
      }

      if (alertsToResolve.isNotEmpty) {
        _activeAlertsController.add(activeAlerts);
      }
    } finally {
      _isProcessing = false;
    }
  }

  String _generateAlertId() {
    return 'alert_${DateTime.now().millisecondsSinceEpoch}_${_activeAlerts.length}';
  }

  void dispose() {
    _processingTimer?.cancel();
    _alertController.close();
    _activeAlertsController.close();
    
    for (final timer in _escalationTimers.values) {
      timer.cancel();
    }
    _escalationTimers.clear();
  }
}

@riverpod
AlertSystemService alertSystemService(Ref ref) {
  final notificationService = ref.watch(notificationServiceProvider);
  final alertStorage = ref.watch(alertStorageProviderProvider);
  final service = AlertSystemService(notificationService, alertStorage);
  
  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
}