import 'dart:convert';
import 'package:monitor/core/constant/key_storage.dart';
import 'package:monitor/core/provider/provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../storage/local_storage.dart';

part 'cache_manager.g.dart';

class CacheManager {
  final LocalStorage _localStorage;
  
  CacheManager(this._localStorage);

  Future<void> cacheData<T>(String key, T data, {Duration? ttl}) async {
    final cacheEntry = CacheEntry(
      data: data,
      timestamp: DateTime.now(),
      ttl: ttl,
    );
    
    await _localStorage.setString(key, jsonEncode(cacheEntry.toJson()));
  }

  Future<T?> getCachedData<T>(String key, T Function(dynamic) fromJson) async {
    final cachedString = _localStorage.getString(key);
    if (cachedString == null) return null;

    try {
      final cacheEntry = CacheEntry.fromJson(jsonDecode(cachedString));
      
      // Check if cache is expired
      if (cacheEntry.isExpired) {
        await _localStorage.remove(key);
        return null;
      }
      
      return fromJson(cacheEntry.data);
    } catch (e) {
      // Invalid cache entry, remove it
      await _localStorage.remove(key);
      return null;
    }
  }

  Future<bool> isCached(String key) async {
    final cachedString = _localStorage.getString(key);
    if (cachedString == null) return false;

    try {
      final cacheEntry = CacheEntry.fromJson(jsonDecode(cachedString));
      return !cacheEntry.isExpired;
    } catch (e) {
      return false;
    }
  }

  Future<void> clearCache() async {
    // Clear all cache entries (implement based on your key naming convention)
    final cacheKeys = [
      StorageKeys.cachedSensors,
      StorageKeys.cachedAlerts,
      StorageKeys.cachedDashboard,
    ];
    
    for (final key in cacheKeys) {
      await _localStorage.remove(key);
    }
  }

  Future<void> clearExpiredCache() async {
    // Implementation would iterate through all cache entries and remove expired ones
    // This is a simplified version
  }
}

class CacheEntry {
  final dynamic data;
  final DateTime timestamp;
  final Duration? ttl;

  CacheEntry({
    required this.data,
    required this.timestamp,
    this.ttl,
  });

  bool get isExpired {
    if (ttl == null) return false;
    return DateTime.now().difference(timestamp) > ttl!;
  }

  Map<String, dynamic> toJson() => {
    'data': data,
    'timestamp': timestamp.toIso8601String(),
    'ttl_seconds': ttl?.inSeconds,
  };

  factory CacheEntry.fromJson(Map<String, dynamic> json) => CacheEntry(
    data: json['data'],
    timestamp: DateTime.parse(json['timestamp']),
    ttl: json['ttl_seconds'] != null 
        ? Duration(seconds: json['ttl_seconds']) 
        : null,
  );
}

@riverpod
CacheManager cacheManager(CacheManagerRef ref) {
  return CacheManager(ref.watch(localStorageProvider));
}
