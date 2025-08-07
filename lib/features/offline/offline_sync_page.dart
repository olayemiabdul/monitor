import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/core/provider/provider.dart';
import 'package:monitor/core/storage/offline_sync_service.dart';
import 'package:monitor/core/storage/storage_model/offline_storage_model.dart';



class OfflineSyncStatusWidget extends ConsumerWidget {
  final bool showDetailedStatus;
  final bool compact;

  const OfflineSyncStatusWidget({
    super.key,
    this.showDetailedStatus = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offlineSyncService = ref.watch(offlineSyncServiceProvider);

    return StreamBuilder<int>(
      stream: offlineSyncService.pendingCountStream,
      initialData: 0,
      builder: (context, pendingSnapshot) {
        return StreamBuilder<SyncStatus>(
          stream: offlineSyncService.syncStatusStream,
          initialData: SyncStatus.pending,
          builder: (context, syncSnapshot) {
            final pendingCount = pendingSnapshot.data ?? 0;
            final syncStatus = syncSnapshot.data ?? SyncStatus.pending;
            final hasNetwork = offlineSyncService.hasNetworkConnection;
            final isSyncing = offlineSyncService.isSyncing;

            if (compact) {
              return _buildCompactStatus(
                context, 
                pendingCount, 
                syncStatus, 
                hasNetwork, 
                isSyncing
              );
            } else {
              return _buildFullStatus(
                context, 
                pendingCount, 
                syncStatus, 
                hasNetwork, 
                isSyncing,
                ref,
              );
            }
          },
        );
      },
    );
  }

  Widget _buildCompactStatus(
    BuildContext context,
    int pendingCount,
    SyncStatus syncStatus,
    bool hasNetwork,
    bool isSyncing,
  ) {
    if (pendingCount == 0 && hasNetwork) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _getStatusColor(syncStatus, hasNetwork).withOpacity(0.1),
        border: Border.all(
          color: _getStatusColor(syncStatus, hasNetwork).withOpacity(0.3),
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: isSyncing
                ? CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(
                      _getStatusColor(syncStatus, hasNetwork),
                    ),
                  )
                : Icon(
                    _getStatusIcon(syncStatus, hasNetwork),
                    size: 16,
                    color: _getStatusColor(syncStatus, hasNetwork),
                  ),
          ),
          if (pendingCount > 0) ...[
            const SizedBox(width: 6),
            Text(
              pendingCount.toString(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: _getStatusColor(syncStatus, hasNetwork),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFullStatus(
    BuildContext context,
    int pendingCount,
    SyncStatus syncStatus,
    bool hasNetwork,
    bool isSyncing,
    WidgetRef ref,
  ) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getStatusIcon(syncStatus, hasNetwork),
                  color: _getStatusColor(syncStatus, hasNetwork),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getStatusTitle(syncStatus, hasNetwork, pendingCount),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isSyncing)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _getStatusDescription(syncStatus, hasNetwork, pendingCount),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            if (showDetailedStatus) ...[
              const SizedBox(height: 12),
              _buildDetailedInfo(context, ref),
            ],
            if (pendingCount > 0 && hasNetwork && !isSyncing) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _forceSyncData(ref),
                  icon: const Icon(Icons.sync, size: 18),
                  label: const Text('Sync Now'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedInfo(BuildContext context, WidgetRef ref) {
    return FutureBuilder<Map<String, dynamic>>(
      future: ref.read(offlineSyncServiceProvider).getSyncStatistics(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final stats = snapshot.data!;
        final lastSync = stats['last_sync'] as String?;
        
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sync Details',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 8),
              _buildDetailRow('Pending Configurations', '${stats['pending_configurations']}'),
              _buildDetailRow('Pending Data Items', '${stats['pending_data_items']}'),
              _buildDetailRow('Network Status', stats['has_network'] ? 'Connected' : 'Offline'),
              if (lastSync != null)
                _buildDetailRow('Last Sync', _formatSyncTime(lastSync)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(SyncStatus status, bool hasNetwork) {
    if (!hasNetwork) return Colors.orange;
    
    switch (status) {
      case SyncStatus.synced:
        return Colors.green;
      case SyncStatus.syncing:
        return Colors.blue;
      case SyncStatus.failed:
        return Colors.red;
      case SyncStatus.pending:
      case SyncStatus.retrying:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(SyncStatus status, bool hasNetwork) {
    if (!hasNetwork) return Icons.cloud_off;
    
    switch (status) {
      case SyncStatus.synced:
        return Icons.cloud_done;
      case SyncStatus.syncing:
        return Icons.sync;
      case SyncStatus.failed:
        return Icons.cloud_off;
      case SyncStatus.pending:
      case SyncStatus.retrying:
        return Icons.cloud_upload;
    }
  }

  String _getStatusTitle(SyncStatus status, bool hasNetwork, int pendingCount) {
    if (!hasNetwork && pendingCount > 0) {
      return 'Offline Mode';
    } else if (pendingCount == 0) {
      return 'All Data Synced';
    }
    
    switch (status) {
      case SyncStatus.synced:
        return 'Data Synced';
      case SyncStatus.syncing:
        return 'Syncing Data...';
      case SyncStatus.failed:
        return 'Sync Failed';
      case SyncStatus.pending:
        return 'Pending Sync';
      case SyncStatus.retrying:
        return 'Retrying Sync...';
    }
  }

  String _getStatusDescription(SyncStatus status, bool hasNetwork, int pendingCount) {
    if (!hasNetwork && pendingCount > 0) {
      return '$pendingCount items saved locally. Will sync when network is available.';
    } else if (pendingCount == 0) {
      return 'All your data has been successfully synced to the server.';
    }
    
    switch (status) {
      case SyncStatus.synced:
        return 'Your data has been successfully synced to the server.';
      case SyncStatus.syncing:
        return 'Uploading $pendingCount items to the server...';
      case SyncStatus.failed:
        return '$pendingCount items failed to sync. Will retry automatically.';
      case SyncStatus.pending:
        return '$pendingCount items waiting to be synced to the server.';
      case SyncStatus.retrying:
        return 'Retrying to sync $pendingCount items...';
    }
  }

  String _formatSyncTime(String isoTime) {
    try {
      final syncTime = DateTime.parse(isoTime);
      final now = DateTime.now();
      final difference = now.difference(syncTime);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else {
        return '${difference.inDays}d ago';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  void _forceSyncData(WidgetRef ref) {
    ref.read(offlineSyncServiceProvider).forceSyncAttempt();
  }
}

// Quick access widget for app bars
class OfflineSyncIndicator extends ConsumerWidget {
  const OfflineSyncIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _showSyncDetails(context, ref),
      child: const OfflineSyncStatusWidget(compact: true),
    );
  }

  void _showSyncDetails(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          child: const OfflineSyncStatusWidget(
            showDetailedStatus: true,
          ),
        ),
      ),
    );
  }
}

// Bottom sheet for detailed sync status
class OfflineSyncBottomSheet extends ConsumerWidget {
  const OfflineSyncBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const OfflineSyncBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offlineSyncService = ref.watch(offlineSyncServiceProvider);
    
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.sync_alt, color: Colors.blue),
                    const SizedBox(width: 8),
                    const Text(
                      'Sync Status',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const OfflineSyncStatusWidget(showDetailedStatus: true),
                      const SizedBox(height: 16),
                      _buildSyncHistory(ref),
                      const SizedBox(height: 16),
                      _buildSyncActions(context, ref),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSyncHistory(WidgetRef ref) {
    return FutureBuilder<List<OfflineSensorConfiguration>>(
      future: ref.read(secureStorageProvider).getOfflineConfigurations(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text('No offline configurations found'),
              ),
            ),
          );
        }

        final configs = snapshot.data!;
        final recentConfigs = configs
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Recent Configurations',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentConfigs.take(10).length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final config = recentConfigs[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(config.status, true).withOpacity(0.1),
                      child: Icon(
                        _getStatusIconForConfig(config.status),
                        color: _getStatusColor(config.status, true),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'Sensor ${config.sensorId}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      '${_formatTimestamp(config.timestamp)} • ${config.status.name.toUpperCase()}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: config.retryCount > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${config.retryCount} retries',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : null,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSyncActions(BuildContext context, WidgetRef ref) {
    final offlineSyncService = ref.watch(offlineSyncServiceProvider);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: offlineSyncService.isSyncing
                    ? null
                    : () => _forceSyncWithFeedback(context, ref),
                icon: offlineSyncService.isSyncing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                label: Text(
                  offlineSyncService.isSyncing ? 'Syncing...' : 'Force Sync Now',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _cleanupOldData(context, ref),
                icon: const Icon(Icons.cleaning_services),
                label: const Text('Cleanup Old Data'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showSyncStatistics(context, ref),
                icon: const Icon(Icons.analytics),
                label: const Text('View Statistics'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(SyncStatus status, bool hasNetwork) {
    if (!hasNetwork) return Colors.orange;
    
    switch (status) {
      case SyncStatus.synced:
        return Colors.green;
      case SyncStatus.syncing:
        return Colors.blue;
      case SyncStatus.failed:
        return Colors.red;
      case SyncStatus.pending:
      case SyncStatus.retrying:
        return Colors.orange;
    }
  }

  IconData _getStatusIconForConfig(SyncStatus status) {
    switch (status) {
      case SyncStatus.synced:
        return Icons.check_circle;
      case SyncStatus.syncing:
        return Icons.sync;
      case SyncStatus.failed:
        return Icons.error;
      case SyncStatus.pending:
        return Icons.schedule;
      case SyncStatus.retrying:
        return Icons.refresh;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  void _forceSyncWithFeedback(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final offlineSyncService = ref.read(offlineSyncServiceProvider);
    
    messenger.showSnackBar(
      const SnackBar(
        content: Text('🔄 Starting sync...'),
        duration: Duration(seconds: 2),
      ),
    );

    final success = await offlineSyncService.forceSyncAttempt();
    
    if (success) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('✅ Sync completed successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            offlineSyncService.hasNetworkConnection 
                ? '❌ Sync failed - check connection'
                : '📶 No network available',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _cleanupOldData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cleanup Old Data'),
        content: const Text(
          'This will remove old synced configurations to free up storage space. '
          'Recent configurations and pending data will be kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cleanup'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(offlineSyncServiceProvider).cleanupOldData();
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🧹 Old data cleaned up successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _showSyncStatistics(BuildContext context, WidgetRef ref) async {
    final stats = await ref.read(offlineSyncServiceProvider).getSyncStatistics();
    
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sync Statistics'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatRow('Total Configurations', '${stats['total_configurations']}'),
              _buildStatRow('Pending Configurations', '${stats['pending_configurations']}'),
              _buildStatRow('Pending Data Items', '${stats['pending_data_items']}'),
              _buildStatRow('Network Status', stats['has_network'] ? '✅ Connected' : '❌ Offline'),
              _buildStatRow('Sync Status', stats['is_syncing'] ? '🔄 Syncing' : '⏸️ Idle'),
              if (stats['last_sync'] != null)
                _buildStatRow('Last Sync', _formatSyncTime(stats['last_sync'])),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatSyncTime(String isoTime) {
    try {
      final syncTime = DateTime.parse(isoTime);
      final now = DateTime.now();
      final difference = now.difference(syncTime);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else {
        return '${difference.inDays}d ago';
      }
    } catch (e) {
      return 'Unknown';
    }
  }
}