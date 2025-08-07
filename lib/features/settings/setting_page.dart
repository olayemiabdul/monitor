import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monitor/core/provider/provider.dart';
import 'package:monitor/core/storage/offline_sync_service.dart';
import 'package:monitor/features/offline/offline_sync_page.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
            context.go('/dashboard'), // Navigate back to dashboard
        ),
        title: const Text('Settings'),
        actions: const [OfflineSyncIndicator(), SizedBox(width: 16)],
      ),
      body: ListView(
        children: [
          // Sync status section
          const ListTile(
            title: Text(
              'Data Synchronization',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const OfflineSyncStatusWidget(),

          const Divider(),

          // Other settings...
          ListTile(
            leading: const Icon(Icons.sync_alt),
            title: const Text('Sync Status Details'),
            subtitle: const Text('View detailed sync information'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () => OfflineSyncBottomSheet.show(context),
          ),

          ListTile(
            leading: const Icon(Icons.storage),
            title: const Text('Storage Management'),
            subtitle: const Text('Manage offline data storage'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () =>
                _showStorageOptions(context), // Fixed: removed trailing comma
          ),
        ],
      ),
    );
  }

  void _showStorageOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Storage Options',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            ListTile(
              leading: const Icon(Icons.cleaning_services),
              title: const Text('Clean Old Data'),
              subtitle: const Text('Remove old synced configurations'),
              onTap: () async {
                Navigator.pop(context);
                await ref.read(offlineSyncServiceProvider).cleanupOldData();

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Old data cleaned successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
            ),

            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Clear All Offline Data'),
              subtitle: const Text('Delete all locally stored data'),
              onTap: () => _confirmClearAllData(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmClearAllData(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'Are you sure you want to delete all offline data? '
          'This action cannot be undone. Any unsynced changes will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close bottom sheet

              await ref.read(secureStorageProvider).clearOfflineData();

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All offline data cleared'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}
