import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:monitor/core/constant/key_storage.dart';
import 'package:monitor/core/storage/storage_model/offline_storage_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';


class SecureStorage {
  static final _storage = FlutterSecureStorage(
    aOptions: const AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: const IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static const _uuid = Uuid();


  Future<void> storeAuthToken(String token) async {
    await _storage.write(key: StorageKeys.authToken, value: token);
  }

  Future<String?> getAuthToken() async {
    return await _storage.read(key: StorageKeys.authToken);
  }

  Future<void> storeRefreshToken(String token) async {
    await _storage.write(key: StorageKeys.refreshToken, value: token);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: StorageKeys.refreshToken);
  }

  Future<void> storeFcmToken(String token) async {
    await _storage.write(key: StorageKeys.fcmTokenKey, value: token);
  }

  Future<String?> getFcmToken() async {
    return await _storage.read(key: StorageKeys.fcmTokenKey);
  }

  Future<void> storeUserId(String userId) async {
    await _storage.write(key: StorageKeys.userIdKey, value: userId);
  }

  Future<String?> getUserId() async {
    return await _storage.read(key: StorageKeys.userIdKey);
  }

  Future<void> storeMqttConfig(String config) async {
    await _storage.write(key: StorageKeys.mqttConfig, value: config);
  }

  Future<String?> getMqttConfig() async {
    return await _storage.read(key: StorageKeys.mqttConfig);
  }

  Future<void> storeUserCredentials(String username, String password) async {
    await _storage.write(key: StorageKeys.username, value: username);
    await _storage.write(key: StorageKeys.password, value: password);
  }

  Future<Map<String, String?>> getUserCredentials() async {
    final username = await _storage.read(key: StorageKeys.username);
    final password = await _storage.read(key: StorageKeys.password);
    return {
      'username': username,
      'password': password,
    };
  }
  
  /// Store sensor configuration offline with automatic sync when network is available
  Future<String> storeSensorConfigurationOffline({
    required String sensorId,
    required Map<String, dynamic> configuration,
    required String userId,
  }) async {
    final configId = _uuid.v4();
    final offlineConfig = OfflineSensorConfiguration(
      id: configId,
      sensorId: sensorId,
      configuration: configuration,
      timestamp: DateTime.now(),
      userId: userId,
    );

    await _addOfflineConfiguration(offlineConfig);
    print('📱 Stored sensor configuration offline: $sensorId');
    
    return configId;
  }

  /// Add configuration to offline storage
  Future<void> _addOfflineConfiguration(OfflineSensorConfiguration config) async {
    final existingConfigs = await getOfflineConfigurations();
    existingConfigs.add(config);
    
    final configsJson = existingConfigs.map((c) => c.toJson()).toList();
    await _storage.write(
      key: StorageKeys.offlineConfigurations,
      value: jsonEncode(configsJson),
    );

    // Update counter for UI feedback
    await _incrementOfflineDataCounter();
  }

  /// Get all offline configurations
  Future<List<OfflineSensorConfiguration>> getOfflineConfigurations() async {
    final configsString = await _storage.read(key: StorageKeys.offlineConfigurations);
    if (configsString == null) return [];

    try {
      final configsList = jsonDecode(configsString) as List;
      return configsList
          .map((json) => OfflineSensorConfiguration.fromJson(json))
          .toList();
    } catch (e) {
      print('❌ Error parsing offline configurations: $e');
      return [];
    }
  }

  /// Get pending configurations that need to be synced
  Future<List<OfflineSensorConfiguration>> getPendingConfigurations() async {
    final allConfigs = await getOfflineConfigurations();
    return allConfigs
        .where((config) => config.status == SyncStatus.pending || 
                          config.status == SyncStatus.failed)
        .toList();
  }

  /// Update configuration sync status
  Future<void> updateConfigurationStatus(
    String configId, 
    SyncStatus status, {
    int? retryCount,
  }) async {
    final configs = await getOfflineConfigurations();
    final configIndex = configs.indexWhere((c) => c.id == configId);
    
    if (configIndex != -1) {
      configs[configIndex] = configs[configIndex].copyWith(
        status: status,
        retryCount: retryCount ?? configs[configIndex].retryCount,
        lastRetryAt: status == SyncStatus.retrying ? DateTime.now() : null,
      );

      final configsJson = configs.map((c) => c.toJson()).toList();
      await _storage.write(
        key: StorageKeys.offlineConfigurations,
        value: jsonEncode(configsJson),
      );

      // Update counter if successfully synced
      if (status == SyncStatus.synced) {
        await _decrementOfflineDataCounter();
      }
    }
  }

  /// Remove successfully synced configurations (optional cleanup)
  Future<void> cleanupSyncedConfigurations({int keepLastN = 50}) async {
    final configs = await getOfflineConfigurations();
    
    // Keep failed/pending configurations and last N synced ones
    final syncedConfigs = configs
        .where((c) => c.status == SyncStatus.synced)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    final configsToKeep = [
      ...configs.where((c) => c.status != SyncStatus.synced),
      ...syncedConfigs.take(keepLastN),
    ];

    final configsJson = configsToKeep.map((c) => c.toJson()).toList();
    await _storage.write(
      key: StorageKeys.offlineConfigurations,
      value: jsonEncode(configsJson),
    );
  }
  /// Add sensor data to offline storage
  /// This method converts camelCase keys to snake_case for database compatibility
Future<void> addOfflineData(Map<String, dynamic> data) async {
  try {
    // Convert camelCase to snake_case for database compatibility
    final dbData = _convertToDbFormat(data);
    
    // Add offline ID and timestamp
    dbData['offline_id'] = _uuid.v4();
    dbData['offline_timestamp'] = DateTime.now().toIso8601String();
    
    // Get existing offline data
    final existingDataString = await _storage.read(key: StorageKeys.pendingSyncData);
    List<Map<String, dynamic>> existingData = [];
    
    if (existingDataString != null) {
      try {
        existingData = List<Map<String, dynamic>>.from(jsonDecode(existingDataString));
      } catch (e) {
        print('❌ Error parsing existing offline data: $e');
      }
    }
    
    existingData.add(dbData);
    
    // Save back to storage
    await _storage.write(
      key: StorageKeys.pendingSyncData,
      value: jsonEncode(existingData),
    );
    
    await _incrementOfflineDataCounter();
    
    if (kDebugMode) {
      print('💾 Added sensor data to offline storage: ${dbData['sensor_id']}');
      print('📊 Total offline items: ${existingData.length}');
    }
  } catch (e) {
    print('❌ Error adding offline data: $e');
    throw e;
  }
}

// Helper method to convert camelCase to snake_case
Map<String, dynamic> _convertToDbFormat(Map<String, dynamic> camelCaseData) {
  return {
    'sensor_id': camelCaseData['sensorId'],
    'sensor_type': camelCaseData['sensorType'] ?? 'gas_detector',
    'gas_level': camelCaseData['gasLevel'],
    'unit': camelCaseData['unit'] ?? '%LEL',
    'timestamp': camelCaseData['timestamp'],
    'status': camelCaseData['status'] ?? 'online',
    'location': camelCaseData['location'],
    'temperature': camelCaseData['temperature'],
    'humidity': camelCaseData['humidity'],
    'pressure': camelCaseData['pressure'],
    'latitude': camelCaseData['latitude'],
    'longitude': camelCaseData['longitude'],
    'metadata': camelCaseData['metadata'],
    'is_calibrated': camelCaseData['isCalibrated'] ?? false,
    'calibration_offset': camelCaseData['calibrationOffset'],
    'battery_level': camelCaseData['batteryLevel'],
    'signal_strength': camelCaseData['signalStrength'],
  };
}

  /// Get count of offline data for UI display
  Future<int> getOfflineDataCount() async {
    final countString = await _storage.read(key: StorageKeys.offlineDataCounter);
    return int.tryParse(countString ?? '0') ?? 0;
  }

  Future<void> _incrementOfflineDataCounter() async {
    final currentCount = await getOfflineDataCount();
    await _storage.write(
      key: StorageKeys.offlineDataCounter,
      value: (currentCount + 1).toString(),
    );
  }

  Future<void> _decrementOfflineDataCounter() async {
    final currentCount = await getOfflineDataCount();
    final newCount = (currentCount - 1).clamp(0, double.infinity).toInt();
    await _storage.write(
      key: StorageKeys.offlineDataCounter,
      value: newCount.toString(),
    );
  }

  /// Store last successful sync timestamp
  Future<void> updateLastSyncTimestamp() async {
    await _storage.write(
      key: StorageKeys.lastSyncTimestamp,
      value: DateTime.now().toIso8601String(),
    );
  }

  /// Get last successful sync timestamp
  Future<DateTime?> getLastSyncTimestamp() async {
    final timestampString = await _storage.read(key: StorageKeys.lastSyncTimestamp);
    if (timestampString == null) return null;
    
    try {
      return DateTime.parse(timestampString);
    } catch (e) {
      return null;
    }
  }

  /// Store generic offline data for syncing later
  Future<void> storeOfflineData(Map<String, dynamic> data) async {
    final existingDataString = await _storage.read(key: StorageKeys.pendingSyncData);
    List<Map<String, dynamic>> existingData = [];
    
    if (existingDataString != null) {
      try {
        existingData = List<Map<String, dynamic>>.from(jsonDecode(existingDataString));
      } catch (e) {
        print('❌ Error parsing existing offline data: $e');
      }
    }

    // Add timestamp and unique ID to the data
    data['offline_id'] = _uuid.v4();
    data['offline_timestamp'] = DateTime.now().toIso8601String();
    
    existingData.add(data);
    
    await _storage.write(
      key: StorageKeys.pendingSyncData,
      value: jsonEncode(existingData),
    );
  }

  /// Get all pending sync data
  Future<List<Map<String, dynamic>>> getPendingSyncData() async {
    final dataString = await _storage.read(key: StorageKeys.pendingSyncData);
    if (dataString == null) return [];

    try {
      return List<Map<String, dynamic>>.from(jsonDecode(dataString));
    } catch (e) {
      print('❌ Error parsing pending sync data: $e');
      return [];
    }
  }

  /// Remove specific offline data after successful sync
  Future<void> removeOfflineData(String offlineId) async {
    final existingData = await getPendingSyncData();
    final filteredData = existingData
        .where((data) => data['offline_id'] != offlineId)
        .toList();
    
    await _storage.write(
      key: StorageKeys.pendingSyncData,
      value: jsonEncode(filteredData),
    );
  }

  /// Clear all offline data
  Future<void> clearOfflineData() async {
    await _storage.delete(key: StorageKeys.offlineConfigurations);
    await _storage.delete(key: StorageKeys.pendingSyncData);
    await _storage.delete(key: StorageKeys.offlineDataCounter);
    await _storage.delete(key: StorageKeys.lastSyncTimestamp);
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  Future<void> deleteKey(String key) async {
    await _storage.delete(key: key);
  }
}

@riverpod
SecureStorage secureStorage(Ref ref) {
  return SecureStorage();
}