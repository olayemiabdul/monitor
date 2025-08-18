import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/core/provider/provider.dart'
    hide restApiServiceProvider;
import 'package:monitor/core/storage/secure_storage.dart';
import 'package:monitor/core/storage/storage_model/offline_storage_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../network/api_client.dart';

part 'offline_sync_service.g.dart';

class OfflineSyncService {
  final SecureStorage _secureStorage;
  final RestApiService _apiService;
  final Connectivity _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _syncTimer;

  bool _isSyncing = false;
  bool _hasNetworkConnection = false;
  bool _isDisposed = false;
  bool _isInitialized = false;
  bool _isLocalDevelopment = false;

  final StreamController<SyncStatus> _syncStatusController =
      StreamController<SyncStatus>.broadcast();
  final StreamController<int> _pendingCountController =
      StreamController<int>.broadcast();

  Stream<SyncStatus> get syncStatusStream => _syncStatusController.stream;
  Stream<int> get pendingCountStream => _pendingCountController.stream;

  bool get hasNetworkConnection => _hasNetworkConnection;
  bool get isSyncing => _isSyncing;
  bool get isInitialized => _isInitialized;

  OfflineSyncService(this._secureStorage, this._apiService, this._connectivity);

  /// Initialize the sync service
  Future<void> initialize() async {
    if (_isDisposed || _isInitialized) return;

    if (kDebugMode) {
      print('🔄 Initializing Offline Sync Service...');
    }

    try {
      // Detect if we're in local development mode
      _isLocalDevelopment =
          kDebugMode; // Assuming local development in debug mode

      // Check initial connectivity
      await _checkConnectivity();

      // Listen to connectivity changes
      _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
        _onConnectivityChanged,
        onError: (error) {
          print('❌ Connectivity subscription error: $error');
        },
      );

      // Start periodic sync attempts (more frequent for local development)
      _startPeriodicSync();

      // Update pending count
      await _updatePendingCount();

      _isInitialized = true;

      // Initial sync attempt if we have network
      if (_hasNetworkConnection) {
        // Shorter delay for local development
        final delay = _isLocalDevelopment
            ? const Duration(seconds: 1)
            : const Duration(seconds: 3);
        Timer(delay, () {
          if (!_isDisposed) {
            syncOfflineData();
          }
        });
      }

      if (kDebugMode) {
        print('✅ Offline Sync Service initialized successfully');
        print('🔧 Local development mode: $_isLocalDevelopment');
      }
    } catch (e) {
      print('❌ Failed to initialize Offline Sync Service: $e');
    }
  }

  /// Check current connectivity status
  Future<void> _checkConnectivity() async {
    if (_isDisposed) return;

    try {
      final connectivityResults = await _connectivity.checkConnectivity();
      final hasConnection = !connectivityResults.contains(
        ConnectivityResult.none,
      );

      if (kDebugMode) {
        print('📶 Connectivity check: $connectivityResults');
      }

      // Always verify with actual network request
      if (hasConnection && !_isDisposed) {
        _hasNetworkConnection = await _verifyNetworkConnection();
      } else {
        _hasNetworkConnection = false;
      }

      if (kDebugMode) {
        print(
          '📶 Final network status: ${_hasNetworkConnection ? "Connected" : "Disconnected"}',
        );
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
      if (kDebugMode) {
        print('🔍 Verifying network connection to API server...');
      }

      // Try health check with shorter timeout for local development
      final response = await _apiService.healthCheck();

      if (response.success) {
        if (kDebugMode) {
          print('✅ Network verification successful - API server is reachable');
        }
        return true;
      } else {
        if (kDebugMode) {
          print('❌ Health check failed: ${response.error}');
        }

        // For local development, also try a basic network check
        if (_isLocalDevelopment) {
          return await _fallbackNetworkCheck();
        }
        return false;
      }
    } catch (e) {
      if (!_isDisposed) {
        print('❌ Network verification failed: $e');

        // For local development, try fallback check
        if (_isLocalDevelopment) {
          return await _fallbackNetworkCheck();
        }
        return false;
      }
      return false;
    }
  }

  /// Fallback network check using a more basic approach
  Future<bool> _fallbackNetworkCheck() async {
    try {
      if (kDebugMode) {
        print('🔍 Performing fallback network check...');
      }

      // For local development, check if we can reach localhost
      if (_isLocalDevelopment) {
        try {
          final socket = await Socket.connect(
            'localhost',
            3000,
            timeout: const Duration(seconds: 5),
          );
          socket.destroy();
          if (kDebugMode) {
            print('✅ Local server reachable on localhost:3000');
          }
          return true;
        } catch (e) {
          if (kDebugMode) {
            print('❌ Local server not reachable: $e');
          }
        }
      }

      // Try external connectivity as fallback
      final result = await InternetAddress.lookup('google.com');
      final hasInternet = result.isNotEmpty && result[0].rawAddress.isNotEmpty;

      if (kDebugMode) {
        print(
          '🌐 External internet check: ${hasInternet ? "Available" : "Not available"}',
        );
      }

      return hasInternet;
    } catch (e) {
      print('❌ Fallback network check failed: $e');
      return false;
    }
  }

  /// Handle connectivity changes
  void _onConnectivityChanged(List<ConnectivityResult> results) async {
    if (_isDisposed) return;

    final result = results.firstOrNull ?? ConnectivityResult.none;
    if (kDebugMode) {
      print('📶 Connectivity changed: $result');
    }

    final wasConnected = _hasNetworkConnection;
    await _checkConnectivity();

    // Only sync if we just got connected and have pending data
    if (!wasConnected && _hasNetworkConnection && !_isDisposed) {
      final pendingCount = await _getPendingDataCount();
      if (pendingCount > 0) {
        if (kDebugMode) {
          print('🚀 Network restored - starting sync for $pendingCount items');
        }
        // Shorter delay for local development
        final delay = _isLocalDevelopment
            ? const Duration(milliseconds: 500)
            : const Duration(seconds: 2);
        Timer(delay, () {
          if (!_isDisposed) {
            syncOfflineData();
          }
        });
      }
    }
  }

  /// Get total pending data count
  Future<int> _getPendingDataCount() async {
    try {
      final configCount =
          (await _secureStorage.getPendingConfigurations()).length;
      final dataCount = (await _secureStorage.getPendingSyncData()).length;
      return configCount + dataCount;
    } catch (e) {
      print('❌ Error getting pending data count: $e');
      return 0;
    }
  }

  /// Start periodic sync attempts
  void _startPeriodicSync() {
    if (_isDisposed) return;

    _syncTimer?.cancel();

    // More frequent sync for local development
    final interval = _isLocalDevelopment
        ? const Duration(minutes: 2) // Every 2 minutes for local testing
        : const Duration(minutes: 10); // Every 10 minutes for production

    _syncTimer = Timer.periodic(interval, (_) {
      if (!_isDisposed && _hasNetworkConnection) {
        _backgroundSync();
      }
    });

    if (kDebugMode) {
      print(
        '⏰ Periodic sync started with ${interval.inMinutes} minute interval',
      );
    }
  }

  /// Background sync with error handling
  void _backgroundSync() async {
    try {
      final pendingCount = await _getPendingDataCount();
      if (pendingCount > 0) {
        if (kDebugMode) {
          print('🔄 Background sync starting for $pendingCount items');
        }
        await syncOfflineData();
      }
    } catch (e) {
      print('❌ Background sync error: $e');
    }
  }

  /// Safely add event to stream controller
  void _safeAddToSyncStatus(SyncStatus status) {
    if (!_isDisposed && !_syncStatusController.isClosed) {
      try {
        _syncStatusController.add(status);
      } catch (e) {
        print('❌ Error adding sync status: $e');
      }
    }
  }

  /// Safely add event to pending count controller
  void _safeAddToPendingCount(int count) {
    if (!_isDisposed && !_pendingCountController.isClosed) {
      try {
        _pendingCountController.add(count);
      } catch (e) {
        print('❌ Error adding pending count: $e');
      }
    }
  }

  /// Main sync method - syncs all offline data
  Future<bool> syncOfflineData() async {
    if (_isDisposed || _isSyncing || !_isInitialized) {
      if (_isSyncing && kDebugMode) {
        print('⏳ Sync already in progress, skipping...');
      }
      return false;
    }

    if (!_hasNetworkConnection) {
      if (kDebugMode) {
        print('📶 No network connection, skipping sync');
      }
      return false;
    }

    // Check if there's actually data to sync
    final pendingCount = await _getPendingDataCount();
    if (pendingCount == 0) {
      if (kDebugMode) {
        print('📱 No pending data to sync');
      }
      return true;
    }

    _isSyncing = true;
    _safeAddToSyncStatus(SyncStatus.syncing);

    if (kDebugMode) {
      print('🔄 Starting offline data sync for $pendingCount items...');
    }

    try {
      // Verify network is still available before starting
      final networkAvailable = await _verifyNetworkConnection();
      if (!networkAvailable) {
        print('❌ Network not available for sync');
        _safeAddToSyncStatus(SyncStatus.failed);
        return false;
      }

      // Sync sensor configurations first
      final configSuccess = await _syncSensorConfigurations();

      // Sync other offline data
      final dataSuccess = await _syncPendingData();

      final overallSuccess = configSuccess && dataSuccess;

      if (!_isDisposed) {
        if (overallSuccess) {
          await _secureStorage.updateLastSyncTimestamp();
          if (kDebugMode) {
            print('✅ Offline sync completed successfully');
          }
          _safeAddToSyncStatus(SyncStatus.synced);
        } else {
          if (kDebugMode) {
            print('⚠️ Offline sync completed with some failures');
          }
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

    try {
      final pendingConfigs = await _secureStorage.getPendingConfigurations();

      if (pendingConfigs.isEmpty) {
        if (kDebugMode) {
          print('📱 No pending sensor configurations to sync');
        }
        return true;
      }

      if (kDebugMode) {
        print('📱 Syncing ${pendingConfigs.length} sensor configurations...');
      }

      int successCount = 0;
      int failureCount = 0;

      for (final config in pendingConfigs) {
        if (_isDisposed) break;

        try {
          // Skip configurations that have failed too many times
          if (config.retryCount >= 5) {
            if (kDebugMode) {
              print('⚠️ Skipping config ${config.id} - too many retries');
            }
            continue;
          }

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

          if (_isDisposed) break;

          if (response.success) {
            await _secureStorage.updateConfigurationStatus(
              config.id,
              SyncStatus.synced,
            );
            successCount++;
            if (kDebugMode) {
              print('✅ Synced configuration for sensor ${config.sensorId}');
            }
          } else {
            await _secureStorage.updateConfigurationStatus(
              config.id,
              SyncStatus.failed,
              retryCount: config.retryCount + 1,
            );
            failureCount++;
            print(
              '❌ Failed to sync configuration for sensor ${config.sensorId}: ${response.error}',
            );
          }
        } catch (e) {
          if (!_isDisposed) {
            await _secureStorage.updateConfigurationStatus(
              config.id,
              SyncStatus.failed,
              retryCount: config.retryCount + 1,
            );
            failureCount++;
            print(
              '❌ Exception syncing configuration for sensor ${config.sensorId}: $e',
            );
          }
        }

        // Add delay between requests to avoid overwhelming the server
        if (!_isDisposed) {
          await Future.delayed(const Duration(milliseconds: 1000));
        }
      }

      if (!_isDisposed && kDebugMode) {
        print(
          '📊 Configuration sync results: $successCount success, $failureCount failed',
        );
      }

      return failureCount == 0;
    } catch (e) {
      print('❌ Error in _syncSensorConfigurations: $e');
      return false;
    }
  }

  /// Sync other pending data
  Future<bool> _syncPendingData() async {
    if (_isDisposed) return false;

    try {
      final pendingData = await _secureStorage.getPendingSyncData();

      if (pendingData.isEmpty) {
        if (kDebugMode) {
          print('📱 No pending generic data to sync');
        }
        return true;
      }

      if (kDebugMode) {
        print('📱 Syncing ${pendingData.length} pending data items...');
      }

      // Process data in smaller batches to avoid overwhelming the server
      const batchSize = 10;
      int totalSuccess = 0;
      int totalFailed = 0;

      for (int i = 0; i < pendingData.length; i += batchSize) {
        if (_isDisposed) break;

        final end = (i + batchSize < pendingData.length)
            ? i + batchSize
            : pendingData.length;
        final batch = pendingData.sublist(i, end);

        try {
          final response = await _apiService.syncOfflineData(batch);

          if (_isDisposed) break;

          if (response.success) {
            // Remove successfully synced data
            for (final dataItem in batch) {
              if (_isDisposed) break;
              await _secureStorage.removeOfflineData(dataItem['offline_id']);
            }
            totalSuccess += batch.length;
            if (kDebugMode) {
              print(
                '✅ Successfully synced batch of ${batch.length} data items',
              );
            }
          } else {
            totalFailed += batch.length;
            print('❌ Failed to sync batch: ${response.error}');
          }
        } catch (e) {
          totalFailed += batch.length;
          print('❌ Exception syncing batch: $e');
        }

        // Small delay between batches
        if (!_isDisposed && i + batchSize < pendingData.length) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      if (!_isDisposed && kDebugMode) {
        print(
          '📊 Data sync results: $totalSuccess success, $totalFailed failed',
        );
      }

      return totalFailed == 0;
    } catch (e) {
      print('❌ Error in _syncPendingData: $e');
      return false;
    }
  }

  /// Update pending count for UI
  Future<void> _updatePendingCount() async {
    if (_isDisposed) return;

    try {
      final totalCount = await _getPendingDataCount();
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

    if (kDebugMode) {
      print('🔧 Force sync requested by user');
    }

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
        'is_initialized': false,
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
        'is_initialized': _isInitialized,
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
        'is_initialized': _isInitialized,
      };
    }
  }

  /// Clean up old synced data
  Future<void> cleanupOldData() async {
    if (_isDisposed) return;

    try {
      await _secureStorage.cleanupSyncedConfigurations();
      if (kDebugMode) {
        print('🧹 Cleaned up old synced data');
      }
    } catch (e) {
      print('❌ Error cleaning up old data: $e');
    }
  }

  void dispose() {
    if (_isDisposed) return;

    if (kDebugMode) {
      print('🗑️ Disposing Offline Sync Service...');
    }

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

  Future<void> saveSensorData(Map<String, dynamic> data) async {
    if (_isDisposed) return;

    // You might add a check here to only save if the data is recent or valid

    if (_hasNetworkConnection) {
      // If we have a network, try to upload immediately
      if (kDebugMode) {
        print(
          '🌐 Network available, attempting to upload sensor data directly...',
        );
      }
      try {
        final response = await _apiService.postSensorReading(data);
        if (response.success) {
          if (kDebugMode) {
            print('✅ Sensor data uploaded successfully.');
          }
        } else {
          if (kDebugMode) {
            print('❌ Direct upload failed, saving offline: ${response.error}');
          }
          await _secureStorage.addOfflineData(data);
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Exception during direct upload, saving offline: $e');
        }
        await _secureStorage.addOfflineData(data);
      }
    } else {
      // No network, save to secure storage
      if (kDebugMode) {
        print('💾 No network, saving sensor data to offline storage.');
      }
      // Save to secure storage for later sync
      if (data['sensor_id'] == null || (data['sensor_id'] as String).isEmpty) {
        if (kDebugMode) {
          print('❌ Sensor ID is missing or empty. Cannot upload data.');
        }
        await _secureStorage.addOfflineData(data);
      }
    }

    _updatePendingCount(); // Trigger a UI update
  }
}

@riverpod
OfflineSyncService offlineSyncService(Ref ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  final apiService = ref.watch(
    restApiServiceProvider,
  ); // Fixed provider reference
  final connectivity = ref.watch(connectivityProvider);

  final service = OfflineSyncService(secureStorage, apiService, connectivity);

  // Initialize the service
  service.initialize();

  ref.onDispose(() {
    service.dispose();
  });

  return service;
}
