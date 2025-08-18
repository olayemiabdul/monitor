import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/config/mqtt/mqtt_client_service.dart';
import 'package:monitor/core/cache/cache_manager.dart';
import 'package:monitor/core/logging/error_logger.dart';
import 'package:monitor/core/network/api_client.dart';

import 'package:monitor/core/network/network_info.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:monitor/core/network/secure_dio_client.dart';
import 'package:monitor/core/security/encryption_service.dart';
import 'package:monitor/core/security/permission_manager.dart';
import 'package:monitor/core/storage/local_storage.dart';
import 'package:monitor/core/storage/offline_sync_service.dart';
import 'package:monitor/core/storage/secure_storage.dart';
import 'package:monitor/data/sensor_repositories/sensor_repository.dart';
import 'package:monitor/features/auth/datasources/auth_local_datasource.dart';
import 'package:monitor/features/auth/datasources/auth_remote_datasource.dart';
import 'package:monitor/features/monitoring/gas_monitor_service.dart';
import 'package:monitor/features/notification/notification_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'provider.g.dart';

@riverpod
Dio secureDio(SecureDioRef ref) {
  return SecureDioClient.createSecureDio();
}

@riverpod
SecureStorage secureStorage(SecureStorageRef ref) {
  return SecureStorage();
}

@riverpod
LocalStorage localStorage(LocalStorageRef ref) {
  return LocalStorage();
}

final connectivityProvider = Provider<Connectivity>((ref) {
  return Connectivity();
});

@riverpod
AppLogger logger(LoggerRef ref) {
  return AppLogger();
}

@riverpod
CacheManager cacheManager(CacheManagerRef ref) {
  return CacheManager(ref.watch(localStorageProvider));
}

@riverpod
EncryptionService encryptionService(EncryptionServiceRef ref) {
  return EncryptionService();
}

@riverpod
PermissionManager permissionManager(PermissionManagerRef ref) {
  return PermissionManager();
}

@riverpod
NetworkInfo networkInfo(NetworkInfoRef ref) {
  return NetworkInfoImpl(Connectivity());
}

@riverpod
AuthRemoteDataSource authRemoteDataSource(AuthRemoteDataSourceRef ref) {
  return AuthRemoteDataSource(ref.watch(secureDioProvider));
}

@riverpod
AuthLocalDataSource authLocalDataSource(AuthLocalDataSourceRef ref) {
  return AuthLocalDataSource(
    ref.watch(secureStorageProvider),
    ref.watch(localStorageProvider),
  );
}

// Provider for sensor readings
final sensorDataProvider = FutureProvider<List<SensorReading>>((ref) async {
  final repository = ref.watch(sensorRepositoryProvider);
  return repository.getSensorReadings();
});
// Provider for active alerts
final activeAlertsProvider = FutureProvider<List<SensorAlert>>((ref) async {
  final repository = ref.watch(sensorRepositoryProvider);
  return repository.getAlerts();
});

// Provider for configurations
final sensorConfigurationsProvider = FutureProvider<List<SensorConfiguration>>((ref) async {
  final repository = ref.watch(sensorRepositoryProvider);
  return repository.getSensorConfigurations();
});
/// for gas monitoring service
final gasMonitorServiceProvider = Provider<GasMonitorService>((ref) {
  final mqttService = ref.watch(mqttClientServiceProvider);
  final notificationService = ref.watch(notificationServiceProvider);
  final offlineSyncService = ref.watch(offlineSyncServiceProvider);
  return GasMonitorService(mqttService, notificationService, offlineSyncService, ref);
});
/// rest api service provider
@riverpod
RestApiService restApiService(Ref ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  final connectivity = ref.watch(connectivityProvider);

  final service = RestApiService(secureStorage, connectivity);
service.initialize('http://192.168.0.222:3000/api/');

  ref.onDispose(service.dispose);

  return service;
}
