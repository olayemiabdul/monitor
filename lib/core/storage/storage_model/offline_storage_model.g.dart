// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_storage_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OfflineSensorConfiguration _$OfflineSensorConfigurationFromJson(
  Map<String, dynamic> json,
) => _OfflineSensorConfiguration(
  id: json['id'] as String,
  sensorId: json['sensorId'] as String,
  configuration: json['configuration'] as Map<String, dynamic>,
  timestamp: DateTime.parse(json['timestamp'] as String),
  userId: json['userId'] as String,
  status:
      $enumDecodeNullable(_$SyncStatusEnumMap, json['status']) ??
      SyncStatus.pending,
  retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
  lastRetryAt: json['lastRetryAt'] == null
      ? null
      : DateTime.parse(json['lastRetryAt'] as String),
);

Map<String, dynamic> _$OfflineSensorConfigurationToJson(
  _OfflineSensorConfiguration instance,
) => <String, dynamic>{
  'id': instance.id,
  'sensorId': instance.sensorId,
  'configuration': instance.configuration,
  'timestamp': instance.timestamp.toIso8601String(),
  'userId': instance.userId,
  'status': _$SyncStatusEnumMap[instance.status]!,
  'retryCount': instance.retryCount,
  'lastRetryAt': instance.lastRetryAt?.toIso8601String(),
};

const _$SyncStatusEnumMap = {
  SyncStatus.pending: 'pending',
  SyncStatus.syncing: 'syncing',
  SyncStatus.synced: 'synced',
  SyncStatus.failed: 'failed',
  SyncStatus.retrying: 'retrying',
};
