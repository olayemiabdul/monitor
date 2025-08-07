import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/core/network/api_client.dart';
import 'package:monitor/core/provider/provider.dart';
import 'package:monitor/core/storage/offline_sync_service.dart';



class AppInitializer {
  static Future<void> initialize(ProviderContainer container) async {
    // Initialize services in the correct order
    final secureStorage = container.read(secureStorageProvider);
    final apiService = container.read(restApiServiceProvider);
    final offlineSyncService = container.read(offlineSyncServiceProvider);

    // Load saved auth token if available
    final authToken = await secureStorage.getAuthToken();
    if (authToken != null) {
      await apiService.setAccessToken(authToken);
    }

    // Initialize offline sync service
    await offlineSyncService.initialize();

    print('✅ App services initialized successfully');
  }
}
