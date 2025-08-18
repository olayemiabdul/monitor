import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monitor/config/mqtt/mqtt_client_service.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:monitor/core/provider/provider.dart';
import 'package:monitor/core/storage/offline_sync_service.dart';
import 'package:monitor/core/storage/storage_model/offline_storage_model.dart';
import 'package:monitor/features/auth/firebase_auth_provider.dart';
import 'package:monitor/features/auth/unified_auth_provider.dart';
import 'package:monitor/features/auth/user.dart';
import 'package:monitor/features/monitoring/gas_monitor_service.dart';
import 'package:monitor/reusable/widget/sensor_card.dart';

class MonitoringPage extends ConsumerStatefulWidget {
  const MonitoringPage({super.key});

  @override
  ConsumerState<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends ConsumerState<MonitoringPage> {
  final Map<String, SensorReading> _latestReadings = {};
  StreamSubscription<SensorReading>? _sensorDataSubscription;
  StreamSubscription<int>? _pendingCountSubscription;
  StreamSubscription<SyncStatus>? _syncStatusSubscription;
  Timer? _statusUpdateTimer;
  Timer? _debugTimer;
  
  int _onlineSensors = 0;
  int _warningSensors = 0;
  int _offlineSensors = 0;
  int _pendingSyncCount = 0;
  SyncStatus _syncStatus = SyncStatus.pending;
  
  // Debug information
  bool _showDebugInfo = false;
  Map<String, dynamic> _syncStats = {};
  String _lastSyncError = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSensorStream();
      _startStatusUpdates();
      _initializeOfflineSync();
      _startDebugTimer();
    });
  }

  void _initializeSensorStream() {
    final gasMonitorService = ref.read(gasMonitorServiceProvider);
    
    // Initialize with existing readings
    _updateLatestReadings(gasMonitorService.recentReadings);
    
    // Listen to new sensor data from the stream
    _sensorDataSubscription = gasMonitorService.sensorDataStream.listen(
      (sensorReading) {
        if (mounted) {
          setState(() {
            _latestReadings[sensorReading.sensorId] = sensorReading;
            _updateSensorStats();
          });
        }
      },
      onError: (error) {
        print('Error listening to sensor data stream: $error');
      },
    );
  }

  void _initializeOfflineSync() {
    final offlineSyncService = ref.read(offlineSyncServiceProvider);
    
    print('🔄 Initializing offline sync in monitoring page...');
    
    // Listen to pending count changes
    _pendingCountSubscription = offlineSyncService.pendingCountStream.listen((count) {
      print('📊 Pending count updated: $count');
      if (mounted) {
        setState(() {
          _pendingSyncCount = count;
        });
      }
    });
    
    // Listen to sync status changes
    _syncStatusSubscription = offlineSyncService.syncStatusStream.listen((status) {
      print('🔄 Sync status changed to: $status');
      if (mounted) {
        setState(() {
          _syncStatus = status;
        });
        
        // Show snackbar for sync results
        if (status == SyncStatus.synced && _pendingSyncCount > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Offline data synced successfully'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        } else if (status == SyncStatus.failed) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Failed to sync offline data: $_lastSyncError'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () => _forceSyncOfflineData(),
              ),
            ),
          );
        }
      }
    });

    // Force initial update of pending count
    _updateSyncStats();
  }

  void _startDebugTimer() {
    _debugTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        _updateSyncStats();
      }
    });
  }

  void _updateSyncStats() async {
    try {
      final offlineSyncService = ref.read(offlineSyncServiceProvider);
      final stats = await offlineSyncService.getSyncStatistics();
      
      if (mounted) {
        setState(() {
          _syncStats = stats;
        });
      }
      
      print('🔍 Sync Stats: $stats');
    } catch (e) {
      print('❌ Error getting sync stats: $e');
      _lastSyncError = e.toString();
    }
  }

  void _updateLatestReadings(List<SensorReading> readings) {
    // Group readings by sensor ID and get the latest reading for each sensor
    for (final reading in readings) {
      if (!_latestReadings.containsKey(reading.sensorId) ||
          reading.timestamp.isAfter(_latestReadings[reading.sensorId]!.timestamp)) {
        _latestReadings[reading.sensorId] = reading;
      }
    }
    _updateSensorStats();
  }

  void _updateSensorStats() {
    _onlineSensors = 0;
    _warningSensors = 0;
    _offlineSensors = 0;
    
    final now = DateTime.now();
    
    for (final reading in _latestReadings.values) {
      // Consider sensor offline if no data received in last 30 seconds
      final isOffline = now.difference(reading.timestamp).inSeconds > 30;
      
      if (isOffline) {
        _offlineSensors++;
      } else if (reading.gasLevel > 50) {
        _warningSensors++;
      } else {
        _onlineSensors++;
      }
    }
  }

  void _startStatusUpdates() {
    // Update sensor status every 10 seconds
    _statusUpdateTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        setState(() {
          _updateSensorStats();
        });
      }
    });
  }

  @override
  void dispose() {
    _sensorDataSubscription?.cancel();
    _pendingCountSubscription?.cancel();
    _syncStatusSubscription?.cancel();
    _statusUpdateTimer?.cancel();
    _debugTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(unifiedAuthNotifierProvider);
    final gasMonitorService = ref.watch(gasMonitorServiceProvider);
    final mqttConnectionState = ref.watch(mqttClientServiceProvider).connectionState;
    final offlineSyncService = ref.watch(offlineSyncServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Sensor Monitor')),
        leading: BackButton(
          onPressed: () => context.go('/dashboard'),
        ),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          // Debug info toggle
          IconButton(
            icon: Icon(_showDebugInfo ? Icons.bug_report : Icons.bug_report_outlined),
            onPressed: () {
              setState(() {
                _showDebugInfo = !_showDebugInfo;
              });
            },
            tooltip: 'Toggle Debug Info',
          ),
          // Offline sync indicator
          if (_pendingSyncCount > 0)
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: Stack(
                children: [
                  Icon(
                    _syncStatus == SyncStatus.syncing 
                        ? Icons.sync 
                        : Icons.cloud_upload,
                    color: _syncStatus == SyncStatus.syncing 
                        ? Colors.orange 
                        : Colors.white70,
                  ),
                  if (_pendingSyncCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          _pendingSyncCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          // Connection status indicator
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: Icon(
              mqttConnectionState == MqttConnectionState.connected
                  ? Icons.wifi
                  : Icons.wifi_off,
              color: mqttConnectionState == MqttConnectionState.connected
                  ? Colors.white
                  : Colors.white70,
            ),
          ),
          // Force sync button
          if (_pendingSyncCount > 0)
            IconButton(
              icon: Icon(
                _syncStatus == SyncStatus.syncing ? Icons.hourglass_empty : Icons.sync,
              ),
              onPressed: _syncStatus == SyncStatus.syncing 
                  ? null 
                  : () => _forceSyncOfflineData(),
              tooltip: 'Sync offline data',
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'refresh':
                  _initializeSensorStream();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sensor data refreshed'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                  break;
                case 'test_data':
                  gasMonitorService.publishTestData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Test data published'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                  break;
                case 'debug_sync':
                  _showSyncDebugDialog();
                  break;
                case 'clear_offline':
                  _clearOfflineData();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: 'refresh',
                child: ListTile(
                  leading: Icon(Icons.refresh),
                  title: Text('Refresh Data'),
                ),
              ),
              const PopupMenuItem(
                value: 'test_data',
                child: ListTile(
                  leading: Icon(Icons.science),
                  title: Text('Publish Test Data'),
                ),
              ),
              const PopupMenuItem(
                value: 'debug_sync',
                child: ListTile(
                  leading: Icon(Icons.bug_report),
                  title: Text('Debug Sync'),
                ),
              ),
              const PopupMenuItem(
                value: 'clear_offline',
                child: ListTile(
                  leading: Icon(Icons.clear_all),
                  title: Text('Clear Offline Data'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Debug information panel
          if (_showDebugInfo)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DEBUG INFO',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Network: ${_syncStats['has_network'] ?? false ? "✅" : "❌"}'),
                  Text('Initialized: ${_syncStats['is_initialized'] ?? false ? "✅" : "❌"}'),
                  Text('Syncing: ${_syncStats['is_syncing'] ?? false ? "🔄" : "⏸️"}'),
                  Text('Pending Configs: ${_syncStats['pending_configurations'] ?? 0}'),
                  Text('Pending Data: ${_syncStats['pending_data_items'] ?? 0}'),
                  Text('Last Sync: ${_syncStats['last_sync'] ?? 'Never'}'),
                  if (_lastSyncError.isNotEmpty)
                    Text('Last Error: $_lastSyncError', style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
          
          // Connection and monitoring status bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: _getStatusBarColor(mqttConnectionState, gasMonitorService, offlineSyncService),
            child: Row(
              children: [
                Icon(
                  _getStatusBarIcon(mqttConnectionState, gasMonitorService, offlineSyncService),
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getStatusBarText(mqttConnectionState, gasMonitorService, offlineSyncService),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (_pendingSyncCount > 0) ...[
                  Icon(
                    _syncStatus == SyncStatus.syncing ? Icons.sync : Icons.cloud_upload,
                    color: Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$_pendingSyncCount pending',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  '${_latestReadings.length} sensors',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: authState.when(
              data: (user) => _buildMonitoringView(context, user),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.refresh(unifiedAuthNotifierProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusBarColor(
    MqttConnectionState mqttState, 
    dynamic gasMonitorService, 
    OfflineSyncService offlineSyncService
  ) {
    if (!offlineSyncService.hasNetworkConnection) {
      return Colors.orange; // Offline mode
    } else if (mqttState == MqttConnectionState.connected) {
      return gasMonitorService.isMonitoring ? Colors.green : Colors.orange;
    } else {
      return Colors.red;
    }
  }

  IconData _getStatusBarIcon(
    MqttConnectionState mqttState, 
    dynamic gasMonitorService, 
    OfflineSyncService offlineSyncService
  ) {
    if (!offlineSyncService.hasNetworkConnection) {
      return Icons.cloud_off;
    } else if (mqttState == MqttConnectionState.connected) {
      return gasMonitorService.isMonitoring ? Icons.sensors : Icons.hourglass_empty;
    } else {
      return Icons.error;
    }
  }

  String _getStatusBarText(
    MqttConnectionState mqttState, 
    dynamic gasMonitorService, 
    OfflineSyncService offlineSyncService
  ) {
    if (!offlineSyncService.hasNetworkConnection) {
      return 'Offline Mode - Data Saved Locally';
    } else if (mqttState == MqttConnectionState.connected) {
      return gasMonitorService.isMonitoring ? 'Live Monitoring Active' : 'Connected - Starting Monitor';
    } else {
      return 'Disconnected - No Sensor Data';
    }
  }

  Future<void> _forceSyncOfflineData() async {
    final offlineSyncService = ref.read(offlineSyncServiceProvider);
    
    print('🔧 Manual sync triggered from UI');
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🔄 Syncing offline data...'),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      final success = await offlineSyncService.forceSyncAttempt();
      
      print('🔧 Manual sync result: $success');
      
      if (!success && !offlineSyncService.hasNetworkConnection) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📶 No network connection available'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('❌ Manual sync error: $e');
      setState(() {
        _lastSyncError = e.toString();
      });
    }
  }

  void _showSyncDebugDialog() async {
    final offlineSyncService = ref.read(offlineSyncServiceProvider);
    final secureStorage = ref.read(secureStorageProvider);
    
    // Get detailed sync information
    final stats = await offlineSyncService.getSyncStatistics();
    final pendingConfigs = await secureStorage.getPendingConfigurations();
    final pendingData = await secureStorage.getPendingSyncData();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sync Debug Information'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDebugRow('Service Initialized', stats['is_initialized'] ?? false),
              _buildDebugRow('Has Network', stats['has_network'] ?? false),
              _buildDebugRow('Is Syncing', stats['is_syncing'] ?? false),
              const Divider(),
              _buildDebugRow('Pending Configurations', stats['pending_configurations']),
              _buildDebugRow('Pending Data Items', stats['pending_data_items']),
              _buildDebugRow('Total Configurations', stats['total_configurations']),
              const Divider(),
              Text('Last Sync: ${stats['last_sync'] ?? 'Never'}'),
              const SizedBox(height: 8),
              if (_lastSyncError.isNotEmpty) ...[
                const Text('Last Error:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                Text(_lastSyncError, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
              ],
              const Text('Pending Configurations:', style: TextStyle(fontWeight: FontWeight.bold)),
              ...pendingConfigs.map((config) => Padding(
                padding: const EdgeInsets.only(left: 16, top: 4),
                child: Text('• ${config.sensorId} (${config.status.name}) - Retries: ${config.retryCount}'),
              )),
              if (pendingConfigs.isEmpty) 
                const Padding(
                  padding: EdgeInsets.only(left: 16),
                  child: Text('None', style: TextStyle(color: Colors.grey)),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (stats['pending_configurations'] > 0 || stats['pending_data_items'] > 0)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _forceSyncOfflineData();
              },
              child: const Text('Force Sync'),
            ),
        ],
      ),
    );
  }

  Widget _buildDebugRow(String label, dynamic value) {
    String displayValue;
    Color? color;
    
    if (value is bool) {
      displayValue = value ? '✅' : '❌';
      color = value ? Colors.green : Colors.red;
    } else {
      displayValue = value.toString();
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(displayValue, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Future<void> _clearOfflineData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Offline Data'),
        content: const Text('Are you sure you want to clear all offline data? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      final secureStorage = ref.read(secureStorageProvider);
      await secureStorage.clearOfflineData();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🗑️ Offline data cleared'),
          backgroundColor: Colors.orange,
        ),
      );
      
      // Refresh stats
      _updateSyncStats();
    }
  }

  Widget _buildMonitoringView(BuildContext context, User? user) {
    if (user == null) {
      return const Center(child: Text('Please log in to view sensor data'));
    }

    return Column(
      children: [
        // Status Overview
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildStatusCard('Online', _onlineSensors, Colors.green, Icons.check_circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatusCard('Warning', _warningSensors, Colors.orange, Icons.warning),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatusCard('Offline', _offlineSensors, Colors.red, Icons.error),
              ),
            ],
          ),
        ),

        // Real-time Sensor Grid with StreamBuilder
        Expanded(
          child: StreamBuilder<SensorReading>(
            stream: ref.read(gasMonitorServiceProvider).sensorDataStream,
            builder: (context, snapshot) {
              // Update the latest readings when new data arrives
              if (snapshot.hasData) {
                final reading = snapshot.data!;
                _latestReadings[reading.sensorId] = reading;
              }
              
              return RefreshIndicator(
                onRefresh: () async {
                  _initializeSensorStream();
                  await _forceSyncOfflineData();
                },
                child: _buildSensorGrid(_latestReadings.values.toList()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSensorGrid(List<SensorReading> readings) {
    if (readings.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.sensors_off,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No sensor data available',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Waiting for sensor readings...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: readings.length,
      itemBuilder: (context, index) {
        final reading = readings[index];
        return RealTimeSensorCard(
          reading: reading,
          onConfigure: () => _configureSensor(context, reading),
        );
      },
    );
  }

  Widget _buildStatusCard(String title, int count, Color color, IconData icon) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                count.toString(),
                key: ValueKey(count),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _configureSensor(BuildContext context, SensorReading reading) async {
    final thresholdController = TextEditingController();
    final calibrationController = TextEditingController();
    final offlineSyncService = ref.read(offlineSyncServiceProvider);
    final secureStorage = ref.read(secureStorageProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.settings,
              color: Colors.blue.shade700,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Configure ${reading.sensorId}'),
            ),
            // Offline indicator
            if (!offlineSyncService.hasNetworkConnection)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'OFFLINE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Location: ${reading.location ?? "Unknown"}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Current Level: ${reading.gasLevel.toStringAsFixed(1)}% LEL'),
              Text('Temperature: ${reading.temperature?.toStringAsFixed(1) ?? "N/A"}°C'),
              Text('Last Update: ${_formatTimestamp(reading.timestamp)}'),
              const SizedBox(height: 16),
              if (!offlineSyncService.hasNetworkConnection)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    border: Border.all(color: Colors.orange.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info, color: Colors.orange, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Configuration will be saved locally and synced when network is available.',
                          style: TextStyle(fontSize: 12, color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              TextField(
                controller: thresholdController,
                decoration: const InputDecoration(
                  labelText: 'Alert Threshold (%)',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., 50',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: calibrationController,
                decoration: const InputDecoration(
                  labelText: 'Calibration Factor',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., 1.0',
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // Prepare configuration data
              final configData = <String, dynamic>{
                'threshold': double.tryParse(thresholdController.text) ?? 50.0,
                'calibration_factor': double.tryParse(calibrationController.text) ?? 1.0,
                'updated_at': DateTime.now().toIso8601String(),
              };

              final userId = await secureStorage.getUserId() ?? 'unknown';
              
              print('🔧 Saving sensor configuration for ${reading.sensorId}');
              print('🔧 Config data: $configData');
              print('🔧 Network available: ${offlineSyncService.hasNetworkConnection}');
              
              try {
                // Always save locally first
                final configId = await secureStorage.storeSensorConfigurationOffline(
                  sensorId: reading.sensorId,
                  configuration: configData,
                  userId: userId,
                );

                print('✅ Configuration saved with ID: $configId');

                // Update sync stats
                _updateSyncStats();

                // Show appropriate feedback
                if (offlineSyncService.hasNetworkConnection) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Configuration saved for ${reading.sensorId}. Syncing...'),
                      backgroundColor: Colors.blue,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                  
                  // Try immediate sync
                  print('🔄 Attempting immediate sync...');
                  final syncResult = await offlineSyncService.forceSyncAttempt();
                  print('🔄 Immediate sync result: $syncResult');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.cloud_off, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text('Configuration saved offline for ${reading.sensorId}'),
                          ),
                        ],
                      ),
                      backgroundColor: Colors.orange,
                      duration: const Duration(seconds: 3),
                      action: SnackBarAction(
                        label: 'Debug',
                        textColor: Colors.white,
                        onPressed: () => _showSyncDebugDialog(),
                      ),
                    ),
                  );
                }
              } catch (e) {
                print('❌ Error saving configuration: $e');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error saving configuration: $e'),
                    backgroundColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inSeconds < 60) {
      return '${difference.inSeconds}s ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else {
      return '${difference.inHours}h ago';
    }
  }
}