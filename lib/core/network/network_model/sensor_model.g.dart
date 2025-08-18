// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sensor_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SensorReading _$SensorReadingFromJson(Map<String, dynamic> json) =>
    _SensorReading(
      sensorId: json['sensorId'] as String,
      type: $enumDecode(_$SensorTypeEnumMap, json['type']),
      gasLevel: (json['gasLevel'] as num).toDouble(),
      unit: json['unit'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: $enumDecode(_$SensorStatusEnumMap, json['status']),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      metadata: json['metadata'] as Map<String, dynamic>?,
      isCalibrated: json['isCalibrated'] as bool? ?? false,
      calibrationOffset: (json['calibrationOffset'] as num?)?.toDouble(),
      location: json['location'] as String?,
      temperature: (json['temperature'] as num?)?.toDouble(),
      humidity: (json['humidity'] as num?)?.toDouble(),
      pressure: (json['pressure'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$SensorReadingToJson(_SensorReading instance) =>
    <String, dynamic>{
      'sensorId': instance.sensorId,
      'type': _$SensorTypeEnumMap[instance.type]!,
      'gasLevel': instance.gasLevel,
      'unit': instance.unit,
      'timestamp': instance.timestamp.toIso8601String(),
      'status': _$SensorStatusEnumMap[instance.status]!,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'metadata': instance.metadata,
      'isCalibrated': instance.isCalibrated,
      'calibrationOffset': instance.calibrationOffset,
      'location': instance.location,
      'temperature': instance.temperature,
      'humidity': instance.humidity,
      'pressure': instance.pressure,
    };

const _$SensorTypeEnumMap = {
  SensorType.gasDetector: 'gas_detector',
  SensorType.pressureSensor: 'pressure_sensor',
  SensorType.temperatureSensor: 'temperature_sensor',
  SensorType.flowMeter: 'flow_meter',
  SensorType.valvePosition: 'valve_position',
  SensorType.levelSensor: 'level_sensor',
  SensorType.vibrationSensor: 'vibration_sensor',
  SensorType.fireDetector: 'fire_detector',
};

const _$SensorStatusEnumMap = {
  SensorStatus.online: 'online',
  SensorStatus.offline: 'offline',
  SensorStatus.error: 'error',
  SensorStatus.maintenance: 'maintenance',
  SensorStatus.calibrating: 'calibrating',
  SensorStatus.unknown: 'unknown',
};

_SensorConfiguration _$SensorConfigurationFromJson(Map<String, dynamic> json) =>
    _SensorConfiguration(
      sensorId: json['sensorId'] as String,
      name: json['name'] as String,
      type: $enumDecode(_$SensorTypeEnumMap, json['type']),
      location: json['location'] as String,
      thresholds: (json['thresholds'] as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, ThresholdConfig.fromJson(e as Map<String, dynamic>)),
      ),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      isActive: json['isActive'] as bool,
      lastCalibration: DateTime.parse(json['lastCalibration'] as String),
      nextCalibrationDue: json['nextCalibrationDue'] == null
          ? null
          : DateTime.parse(json['nextCalibrationDue'] as String),
      description: json['description'] as String?,
      settings: json['settings'] as Map<String, dynamic>?,
      reportingInterval: (json['reportingInterval'] as num?)?.toInt() ?? 60,
      alertEnabled: json['alertEnabled'] as bool? ?? true,
    );

Map<String, dynamic> _$SensorConfigurationToJson(
  _SensorConfiguration instance,
) => <String, dynamic>{
  'sensorId': instance.sensorId,
  'name': instance.name,
  'type': _$SensorTypeEnumMap[instance.type]!,
  'location': instance.location,
  'thresholds': instance.thresholds,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'isActive': instance.isActive,
  'lastCalibration': instance.lastCalibration.toIso8601String(),
  'nextCalibrationDue': instance.nextCalibrationDue?.toIso8601String(),
  'description': instance.description,
  'settings': instance.settings,
  'reportingInterval': instance.reportingInterval,
  'alertEnabled': instance.alertEnabled,
};

_ThresholdConfig _$ThresholdConfigFromJson(Map<String, dynamic> json) =>
    _ThresholdConfig(
      warningMin: (json['warningMin'] as num).toDouble(),
      warningMax: (json['warningMax'] as num).toDouble(),
      criticalMin: (json['criticalMin'] as num).toDouble(),
      criticalMax: (json['criticalMax'] as num).toDouble(),
      priority:
          $enumDecodeNullable(_$AlertPriorityEnumMap, json['priority']) ??
          AlertPriority.medium,
      enabled: json['enabled'] as bool? ?? true,
    );

Map<String, dynamic> _$ThresholdConfigToJson(_ThresholdConfig instance) =>
    <String, dynamic>{
      'warningMin': instance.warningMin,
      'warningMax': instance.warningMax,
      'criticalMin': instance.criticalMin,
      'criticalMax': instance.criticalMax,
      'priority': _$AlertPriorityEnumMap[instance.priority]!,
      'enabled': instance.enabled,
    };

const _$AlertPriorityEnumMap = {
  AlertPriority.low: 'low',
  AlertPriority.medium: 'medium',
  AlertPriority.high: 'high',
  AlertPriority.critical: 'critical',
  AlertPriority.emergency: 'emergency',
};

_SensorAlert _$SensorAlertFromJson(Map<String, dynamic> json) => _SensorAlert(
  id: json['id'] as String,
  sensorId: json['sensorId'] as String,
  sensorName: json['sensorName'] as String,
  type: $enumDecode(_$AlertTypeEnumMap, json['type']),
  priority: $enumDecode(_$AlertPriorityEnumMap, json['priority']),
  message: json['message'] as String,
  triggerValue: (json['triggerValue'] as num).toDouble(),
  thresholdValue: (json['thresholdValue'] as num).toDouble(),
  unit: json['unit'] as String,
  timestamp: DateTime.parse(json['timestamp'] as String),
  status: $enumDecode(_$AlertStatusEnumMap, json['status']),
  acknowledgedBy: json['acknowledgedBy'] as String?,
  acknowledgedAt: json['acknowledgedAt'] == null
      ? null
      : DateTime.parse(json['acknowledgedAt'] as String),
  resolvedBy: json['resolvedBy'] as String?,
  resolvedAt: json['resolvedAt'] == null
      ? null
      : DateTime.parse(json['resolvedAt'] as String),
  notes: json['notes'] as String?,
  metadata: json['metadata'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$SensorAlertToJson(_SensorAlert instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sensorId': instance.sensorId,
      'sensorName': instance.sensorName,
      'type': _$AlertTypeEnumMap[instance.type]!,
      'priority': _$AlertPriorityEnumMap[instance.priority]!,
      'message': instance.message,
      'triggerValue': instance.triggerValue,
      'thresholdValue': instance.thresholdValue,
      'unit': instance.unit,
      'timestamp': instance.timestamp.toIso8601String(),
      'status': _$AlertStatusEnumMap[instance.status]!,
      'acknowledgedBy': instance.acknowledgedBy,
      'acknowledgedAt': instance.acknowledgedAt?.toIso8601String(),
      'resolvedBy': instance.resolvedBy,
      'resolvedAt': instance.resolvedAt?.toIso8601String(),
      'notes': instance.notes,
      'metadata': instance.metadata,
    };

const _$AlertTypeEnumMap = {
  AlertType.thresholdExceeded: 'threshold_exceeded',
  AlertType.sensorOffline: 'sensor_offline',
  AlertType.calibrationDue: 'calibration_due',
  AlertType.communicationLost: 'communication_lost',
  AlertType.batteryLow: 'battery_low',
  AlertType.maintenanceRequired: 'maintenance_required',
  AlertType.emergencyStop: 'emergency_stop',
};

const _$AlertStatusEnumMap = {
  AlertStatus.active: 'active',
  AlertStatus.acknowledged: 'acknowledged',
  AlertStatus.resolved: 'resolved',
  AlertStatus.dismissed: 'dismissed',
};
