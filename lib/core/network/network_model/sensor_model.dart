

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sensor_model.freezed.dart';
part 'sensor_model.g.dart';

@freezed
abstract class SensorReading with _$SensorReading {
  const factory SensorReading({
    required String sensorId,
    required SensorType type, // <-- CHANGE: Use the enum
    required double gasLevel,
    required String unit,
    required DateTime timestamp,
    required SensorStatus status,
    required double? latitude,
    required double? longitude,
    Map<String, dynamic>? metadata,
    @Default(false) bool isCalibrated,
    double? calibrationOffset,
    String? location,
    double? temperature,
    double? humidity,
    double? pressure,
  }) = _SensorReading;

  factory SensorReading.fromJson(Map<String, dynamic> json) => _$SensorReadingFromJson(json);

  factory SensorReading.fromMqttPayload(String sensorId, Map<String, dynamic> payload) {
    return SensorReading(
      sensorId: sensorId,
      // CHANGE: Correctly parse the string to the enum, with a fallback
      type: SensorType.values.firstWhere(
        (t) => t.name == payload['sensor_type'],
        orElse: () => SensorType.gasDetector, // Use a sensible default
      ),
      gasLevel: (payload['gas_level'] as num?)?.toDouble() ?? 0.0,
      unit: payload['unit'] ?? '',
      timestamp: DateTime.tryParse(payload['timestamp'] ?? '') ?? DateTime.now(),
      status: SensorStatus.values.firstWhere(
        (s) => s.name == payload['status'],
        orElse: () => SensorStatus.unknown,
      ),
      location: payload['location'] as String?,
      temperature: (payload['temperature'] as num?)?.toDouble(),
      humidity: (payload['humidity'] as num?)?.toDouble(),
      pressure: (payload['pressure'] as num?)?.toDouble(),
      latitude: (payload['latitude'] as num?)?.toDouble(),
      longitude: (payload['longitude'] as num?)?.toDouble(),
      metadata: payload['metadata'] as Map<String, dynamic>?,
      isCalibrated: payload['is_calibrated'] as bool? ?? false,
      calibrationOffset: (payload['calibration_offset'] as num?)?.toDouble(),
    );
  }
}
enum SensorStatus {
  @JsonValue('online')
  online,
  @JsonValue('offline')
  offline,
  @JsonValue('error')
  error,
  @JsonValue('maintenance')
  maintenance,
  @JsonValue('calibrating')
  calibrating,
  @JsonValue('unknown')
  unknown,
}

enum SensorType {
  @JsonValue('gas_detector')
  gasDetector,
  @JsonValue('pressure_sensor')
  pressureSensor,
  @JsonValue('temperature_sensor')
  temperatureSensor,
  @JsonValue('flow_meter')
  flowMeter,
  @JsonValue('valve_position')
  valvePosition,
  @JsonValue('level_sensor')
  levelSensor,
  @JsonValue('vibration_sensor')
  vibrationSensor,
  @JsonValue('fire_detector')
  fireDetector,
}

@freezed
abstract class SensorConfiguration with _$SensorConfiguration {
  const factory SensorConfiguration({
    required String sensorId,
    required String name,
    required SensorType type,
    required String location,
    required Map<String, ThresholdConfig> thresholds,
    required double latitude,
    required double longitude,
    required bool isActive,
    required DateTime lastCalibration,
    DateTime? nextCalibrationDue,
    String? description,
    Map<String, dynamic>? settings,
    @Default(60) int reportingInterval, // seconds
    @Default(true) bool alertEnabled,
  }) = _SensorConfiguration;

  factory SensorConfiguration.fromJson(Map<String, dynamic> json) => _$SensorConfigurationFromJson(json);
}

@freezed
abstract class ThresholdConfig with _$ThresholdConfig {
  const factory ThresholdConfig({
    required double warningMin,
    required double warningMax,
    required double criticalMin,
    required double criticalMax,
    @Default(AlertPriority.medium) AlertPriority priority,
    @Default(true) bool enabled,
  }) = _ThresholdConfig;

  factory ThresholdConfig.fromJson(Map<String, dynamic> json) => _$ThresholdConfigFromJson(json);
}

enum AlertPriority {
  @JsonValue('low')
  low,
  @JsonValue('medium')
  medium,
  @JsonValue('high')
  high,
  @JsonValue('critical')
  critical,
  @JsonValue('emergency')
  emergency,
}

@freezed
abstract class SensorAlert with _$SensorAlert {
  const factory SensorAlert({
    required String id,
    required String sensorId,
    required String sensorName,
    required AlertType type,
    required AlertPriority priority,
    required String message,
    required double triggerValue,
    required double thresholdValue,
    required String unit,
    required DateTime timestamp,
    required AlertStatus status,
    String? acknowledgedBy,
    DateTime? acknowledgedAt,
    String? resolvedBy,
    DateTime? resolvedAt,
    String? notes,
    Map<String, dynamic>? metadata,
  }) = _SensorAlert;

  factory SensorAlert.fromJson(Map<String, dynamic> json) => _$SensorAlertFromJson(json);
}

enum AlertType {
  @JsonValue('threshold_exceeded')
  thresholdExceeded,
  @JsonValue('sensor_offline')
  sensorOffline,
  @JsonValue('calibration_due')
  calibrationDue,
  @JsonValue('communication_lost')
  communicationLost,
  @JsonValue('battery_low')
  batteryLow,
  @JsonValue('maintenance_required')
  maintenanceRequired,
  @JsonValue('emergency_stop')
  emergencyStop,
}

enum AlertStatus {
  @JsonValue('active')
  active,
  @JsonValue('acknowledged')
  acknowledged,
  @JsonValue('resolved')
  resolved,
  @JsonValue('dismissed')
  dismissed,
}