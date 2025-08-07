// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sensor_reading.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SensorReading _$SensorReadingFromJson(Map<String, dynamic> json) =>
    _SensorReading(
      sensorId: json['sensorId'] as String,
      value: (json['value'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$SensorReadingToJson(_SensorReading instance) =>
    <String, dynamic>{
      'sensorId': instance.sensorId,
      'value': instance.value,
      'timestamp': instance.timestamp.toIso8601String(),
    };
