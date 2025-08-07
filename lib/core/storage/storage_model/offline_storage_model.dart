import 'package:freezed_annotation/freezed_annotation.dart';

part 'offline_storage_model.freezed.dart';
part 'offline_storage_model.g.dart';

@freezed
abstract class OfflineSensorConfiguration with _$OfflineSensorConfiguration {
  const factory OfflineSensorConfiguration({
    required String id,
    required String sensorId,
    required Map<String, dynamic> configuration,
    required DateTime timestamp,
    required String userId,
    @Default(SyncStatus.pending) SyncStatus status,
    @Default(0) int retryCount,
    DateTime? lastRetryAt,
  }) = _OfflineSensorConfiguration;

  factory OfflineSensorConfiguration.fromJson(Map<String, dynamic> json) =>
      _$OfflineSensorConfigurationFromJson(json);
}

enum SyncStatus {
  pending,
  syncing,
  synced,
  failed,
  retrying,
}