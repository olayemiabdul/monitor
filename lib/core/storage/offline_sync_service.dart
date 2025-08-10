import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/core/provider/provider.dart';
import 'package:monitor/core/storage/secure_storage.dart';
import 'package:monitor/core/storage/storage_model/offline_storage_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../network/api_client.dart' hide restApiServiceProvider;

part 'offline_sync_service.g.dart';

class OfflineSyncService {
  final SecureStorage _secureStorage;
  final RestApiService _apiService;
  final Connectivity _connectivity;
  
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _syncTimer;
  
  bool _isSyncing = false;
  bool _hasNetworkConnection = false;
  bool _isDisposed = false; // Track disposal state
  
  final StreamController<SyncStatus> _syncStatusController = 
      StreamController<SyncStatus>.broadcast();
  final StreamController<int> _pendingCountController = 
      StreamController<int>.broadcast();

  Stream<SyncStatus> get syncStatusStream => _syncStatusController.stream;
  Stream<int> get pendingCountStream => _pendingCountController.stream;
  
  bool get hasNetworkConnection => _hasNetworkConnection;
  bool get isSyncing => _isSyncing;

  OfflineSyncService(this._secureStorage, this._apiService, this._connectivity);

  /// Initialize the sync service
  Future<void> initialize() async {
    if (_isDisposed) return;
    
    if (kDebugMode) {
      print('🔄 Initializing Offline Sync Service...');
    }
    
    // Check initial connectivity
    await _checkConnectivity();
    
    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
    );
    
    // Start periodic sync attempts
    _startPeriodicSync();
    
    // Update pending count
    await _updatePendingCount();
    
    if (kDebugMode) {
      print('✅ Offline Sync Service initialized');
    }
  }

  /// Check current connectivity status
  Future<void> _checkConnectivity() async {
    if (_isDisposed) return;
    
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      final hasConnection = connectivityResult != ConnectivityResult.none;
      
      // Double-check with actual network request if connectivity shows available
      if (hasConnection && !_isDisposed) {
        _hasNetworkConnection = await _verifyNetworkConnection();
      } else {
        _hasNetworkConnection = false;
      }
      
      if (kDebugMode) {
        print('📶 Network status: ${_hasNetworkConnection ? "Connected" : "Disconnected"}');
      }
    } catch (e) {
      if (!_isDisposed) {
        print('❌ Error checking connectivity: $e');
        _hasNetworkConnection = false;
      }
    }
  }

  /// Verify actual network connection with server
  Future<bool> _verifyNetworkConnection() async {
    if (_isDisposed) return false;
    
    try {
      final response = await _apiService.healthCheck();
      return response.success;
    } catch (e) {
      if (!_isDisposed) {
        print('❌ Network verification failed: $e');
      }
      return false;
    }
  }

  /// Handle connectivity changes
  void _onConnectivityChanged(List<ConnectivityResult> results) async {
    if (_isDisposed) return;
    
    final result = results.firstOrNull ?? ConnectivityResult.none;
    print('📶 Connectivity changed: $result');

    final wasConnected = _hasNetworkConnection;
    await _checkConnectivity();

    if (!wasConnected && _hasNetworkConnection && !_isDisposed) {
      print('🚀 Network restored - starting immediate sync');
      await syncOfflineData();
    }
  }

  /// Start periodic sync attempts
  void _startPeriodicSync() {
    if (_isDisposed) return;
    
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(
      const Duration(minutes: 5), // Sync every 5 minutes
      (_) {
        if (!_isDisposed) {
          syncOfflineData();
        }
      },
    );
  }

  /// Safely add event to stream controller
  void _safeAddToSyncStatus(SyncStatus status) {
    if (!_isDisposed && !_syncStatusController.isClosed) {
      _syncStatusController.add(status);
    }
  }

  /// Safely add event to pending count controller
  void _safeAddToPendingCount(int count) {
    if (!_isDisposed && !_pendingCountController.isClosed) {
      _pendingCountController.add(count);
    }
  }

  /// Main sync method - syncs all offline data
  Future<bool> syncOfflineData() async {
    if (_isDisposed || _isSyncing) {
      if (_isSyncing) {
        print('⏳ Sync already in progress, skipping...');
      }
      return false;
    }

    if (!_hasNetworkConnection) {
      print('📶 No network connection, skipping sync');
      return false;
    }

    _isSyncing = true;
    _safeAddToSyncStatus(SyncStatus.syncing);
    
    print('🔄 Starting offline data sync...');
    
    try {
      // Sync sensor configurations
      final configSuccess = await _syncSensorConfigurations();
      
      // Sync other offline data
      final dataSuccess = await _syncPendingData();
      
      final overallSuccess = configSuccess && dataSuccess;
      
      if (!_isDisposed) {
        if (overallSuccess) {
          await _secureStorage.updateLastSyncTimestamp();
          print('✅ Offline sync completed successfully');
          _safeAddToSyncStatus(SyncStatus.synced);
        } else {
          print('⚠️ Offline sync completed with some failures');
          _safeAddToSyncStatus(SyncStatus.failed);
        }
        
        await _updatePendingCount();
      }
      
      return overallSuccess;
      
    } catch (e) {
      if (!_isDisposed) {
        print('❌ Offline sync error: $e');
        _safeAddToSyncStatus(SyncStatus.failed);
      }
      return false;
    } finally {
      _isSyncing = false;
    }
  }

  /// Sync sensor configurations
  Future<bool> _syncSensorConfigurations() async {
    if (_isDisposed) return false;
    
    final pendingConfigs = await _secureStorage.getPendingConfigurations();
    
    if (pendingConfigs.isEmpty) {
      print('📱 No pending sensor configurations to sync');
      return true;
    }

    print('📱 Syncing ${pendingConfigs.length} sensor configurations...');
    
    int successCount = 0;
    int failureCount = 0;
    
    for (final config in pendingConfigs) {
      if (_isDisposed) break; // Exit early if disposed
      
      try {
        // Mark as syncing
        await _secureStorage.updateConfigurationStatus(
          config.id, 
          SyncStatus.syncing,
        );

        // Try to sync with API
        final response = await _apiService.updateSensorConfiguration(
          config.sensorId,
          config.configuration,
        );

        if (_isDisposed) break; // Check again after async operation

        if (response.success) {
          // Mark as synced
          await _secureStorage.updateConfigurationStatus(
            config.id, 
            SyncStatus.synced,
          );
          successCount++;
          print('✅ Synced configuration for sensor ${config.sensorId}');
        } else {
          // Mark as failed and increment retry count
          await _secureStorage.updateConfigurationStatus(
            config.id, 
            SyncStatus.failed,
            retryCount: config.retryCount + 1,
          );
          failureCount++;
          print('❌ Failed to sync configuration for sensor ${config.sensorId}: ${response.error}');
        }
      } catch (e) {
        if (!_isDisposed) {
          // Mark as failed
          await _secureStorage.updateConfigurationStatus(
            config.id, 
            SyncStatus.failed,
            retryCount: config.retryCount + 1,
          );
          failureCount++;
          print('❌ Exception syncing configuration for sensor ${config.sensorId}: $e');
        }
      }

      // Small delay between requests to avoid overwhelming the server
      if (!_isDisposed) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }

    if (!_isDisposed) {
      print('📊 Configuration sync results: $successCount success, $failureCount failed');
    }
    return failureCount == 0;
  }

  /// Sync other pending data
  Future<bool> _syncPendingData() async {
    if (_isDisposed) return false;
    
    final pendingData = await _secureStorage.getPendingSyncData();
    
    if (pendingData.isEmpty) {
      print('📱 No pending generic data to sync');
      return true;
    }

    print('📱 Syncing ${pendingData.length} pending data items...');
    
    try {
      final response = await _apiService.syncOfflineData(pendingData);
      
      if (_isDisposed) return false;
      
      if (response.success) {
        // Remove successfully synced data
        for (final dataItem in pendingData) {
          if (_isDisposed) break;
          await _secureStorage.removeOfflineData(dataItem['offline_id']);
        }
        if (!_isDisposed) {
          print('✅ Successfully synced ${pendingData.length} data items');
        }
        return true;
      } else {
        if (!_isDisposed) {
          print('❌ Failed to sync pending data: ${response.error}');
        }
        return false;
      }
    } catch (e) {
      if (!_isDisposed) {
        print('❌ Exception syncing pending data: $e');
      }
      return false;
    }
  }

  /// Update pending count for UI
  Future<void> _updatePendingCount() async {
    if (_isDisposed) return;
    
    try {
      final configCount = (await _secureStorage.getPendingConfigurations()).length;
      final dataCount = (await _secureStorage.getPendingSyncData()).length;
      final totalCount = configCount + dataCount;
      
      _safeAddToPendingCount(totalCount);
    } catch (e) {
      if (!_isDisposed) {
        print('❌ Error updating pending count: $e');
      }
    }
  }

  /// Force sync attempt (called manually by user)
  Future<bool> forceSyncAttempt() async {
    if (_isDisposed) return false;
    
    print('🔧 Force sync requested by user');
    
    // First check connectivity
    await _checkConnectivity();
    
    if (!_hasNetworkConnection) {
      _safeAddToSyncStatus(SyncStatus.failed);
      return false;
    }
    
    return await syncOfflineData();
  }

  /// Get sync statistics
  Future<Map<String, dynamic>> getSyncStatistics() async {
    if (_isDisposed) {
      return {
        'total_configurations': 0,
        'pending_configurations': 0,
        'pending_data_items': 0,
        'last_sync': null,
        'has_network': false,
        'is_syncing': false,
      };
    }
    
    try {
      final allConfigs = await _secureStorage.getOfflineConfigurations();
      final pendingConfigs = await _secureStorage.getPendingConfigurations();
      final pendingData = await _secureStorage.getPendingSyncData();
      final lastSync = await _secureStorage.getLastSyncTimestamp();
      
      return {
        'total_configurations': allConfigs.length,
        'pending_configurations': pendingConfigs.length,
        'pending_data_items': pendingData.length,
        'last_sync': lastSync?.toIso8601String(),
        'has_network': _hasNetworkConnection,
        'is_syncing': _isSyncing,
      };
    } catch (e) {
      print('❌ Error getting sync statistics: $e');
      return {
        'total_configurations': 0,
        'pending_configurations': 0,
        'pending_data_items': 0,
        'last_sync': null,
        'has_network': _hasNetworkConnection,
        'is_syncing': _isSyncing,
      };
    }
  }

  /// Clean up old synced data
  Future<void> cleanupOldData() async {
    if (_isDisposed) return;
    
    try {
      await _secureStorage.cleanupSyncedConfigurations();
      print('🧹 Cleaned up old synced data');
    } catch (e) {
      print('❌ Error cleaning up old data: $e');
    }
  }

  void dispose() {
    if (_isDisposed) return;
    
    print('🗑️ Disposing Offline Sync Service...');
    
    _isDisposed = true;
    
    // Cancel subscriptions and timers first
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    
    _syncTimer?.cancel();
    _syncTimer = null;
    
    // Close stream controllers
    if (!_syncStatusController.isClosed) {
      _syncStatusController.close();
    }
    if (!_pendingCountController.isClosed) {
      _pendingCountController.close();
    }
  }
}

@riverpod
OfflineSyncService offlineSyncService(Ref ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  final apiService = ref.watch(restApiServiceProvider);
  final connectivity = Connectivity();
  
  final service = OfflineSyncService(secureStorage, apiService, connectivity);
  
  // Initialize the service
  service.initialize();
  
  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
}