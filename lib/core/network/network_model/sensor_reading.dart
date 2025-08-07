import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sensor_reading.freezed.dart';  // Fixed naming
part 'sensor_reading.g.dart';        // Fixed naming

@freezed
abstract class SensorReading with _$SensorReading {
  const factory SensorReading({
    required String sensorId,
    required double value,
    required DateTime timestamp,
    // ... other fields like units, type, etc.
  }) = _SensorReading;
  
  factory SensorReading.fromJson(Map<String, dynamic> json) => _$SensorReadingFromJson(json);
}