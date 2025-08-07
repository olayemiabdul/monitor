// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AlertData _$AlertDataFromJson(Map<String, dynamic> json) => _AlertData(
  id: json['id'] as String,
  sensorId: json['sensorId'] as String,
  message: json['message'] as String,
  timestamp: DateTime.parse(json['timestamp'] as String),
  acknowledged: json['acknowledged'] as bool? ?? false,
);

Map<String, dynamic> _$AlertDataToJson(_AlertData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sensorId': instance.sensorId,
      'message': instance.message,
      'timestamp': instance.timestamp.toIso8601String(),
      'acknowledged': instance.acknowledged,
    };
