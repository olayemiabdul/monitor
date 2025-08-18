import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:monitor/core/provider/provider.dart'
    hide restApiServiceProvider;
import 'package:monitor/core/storage/secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_client.g.dart';

class ApiResponse<T> {
  final T? data;
  final String? error;
  final int statusCode;
  final bool success;

  ApiResponse({
    this.data,
    this.error,
    required this.statusCode,
    required this.success,
  });

  factory ApiResponse.success(T data, int statusCode) {
    return ApiResponse(data: data, statusCode: statusCode, success: true);
  }

  factory ApiResponse.error(String error, int statusCode) {
    return ApiResponse(error: error, statusCode: statusCode, success: false);
  }
}

class RestApiService {
  late final Dio _dio;
  final SecureStorage _secureStorage;
  final Connectivity _connectivity;
  String? _baseUrl;
  String? _accessToken;
  bool _isLocalDevelopment = false;

  RestApiService(this._secureStorage, this._connectivity) : _dio = Dio() {
    _setupInterceptors();
  }

  void initialize(String baseUrl) {
    _baseUrl = baseUrl;
    _isLocalDevelopment =
        baseUrl.contains('localhost') ||
        baseUrl.contains('127.0.0.1') ||
        baseUrl.contains('10.0.2.2');

    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.options.sendTimeout = const Duration(seconds: 30);

    if (kDebugMode) {
      print('🔧 API Service initialized with base URL: $baseUrl');
      print('🔧 Local development mode: $_isLocalDevelopment');
    }
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add authentication token
          if (_accessToken != null) {
            options.headers['Authorization'] = 'Bearer $_accessToken';
          }

          // Add common headers
          options.headers['Content-Type'] = 'application/json';
          options.headers['Accept'] = 'application/json';
          options.headers['X-Client-Platform'] = Platform.operatingSystem;
          options.headers['X-Client-Version'] = '1.0.0';

          if (kDebugMode) {
            print('🔧 API Request: ${options.method} ${options.path}');
          }

          handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print(
              '✅ API Response: ${response.statusCode} ${response.requestOptions.path}',
            );
          }
          handler.next(response);
        },
        onError: (error, handler) async {
          if (kDebugMode) {
            print(
              '❌ API Error: ${error.response?.statusCode} ${error.requestOptions.path} - ${error.message}',
            );
          }

          if (error.response?.statusCode == 401) {
            // Token expired, try to refresh
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Retry the request
              final options = error.requestOptions;
              options.headers['Authorization'] = 'Bearer $_accessToken';
              try {
                final response = await _dio.fetch(options);
                handler.resolve(response);
                return;
              } catch (e) {
                // If retry also fails, continue with error
              }
            }
          }
          handler.next(error);
        },
      ),
    );

    // Add logging interceptor in debug mode
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          error: true,
          logPrint: (object) => print('[API] $object'),
        ),
      );
    }
  }

  Future<void> setAccessToken(String token) async {
    _accessToken = token;
    await _secureStorage.storeAuthToken(token);
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _dio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200) {
        final newToken = response.data['access_token'];
        await setAccessToken(newToken);
        return true;
      }
    } catch (e) {
      print('Token refresh failed: $e');
    }
    return false;
  }

  // Enhanced health check with better local network detection
  Future<ApiResponse<Map<String, dynamic>>> healthCheck() async {
    try {
      if (kDebugMode) {
        print('🏥 Performing health check to $_baseUrl...');
      }

      final response = await _dio.get(
        '/health', // This should be just '/health' since baseUrl includes '/api/'
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (kDebugMode) {
        print('✅ Health check successful: ${response.statusCode}');
      }

      return ApiResponse.success(response.data, response.statusCode!);
    } on DioException catch (e) {
      if (kDebugMode) {
        print('❌ Health check failed: ${e.message}');
        if (e.response != null) {
          print('❌ Response status: ${e.response!.statusCode}');
          print('❌ Response data: ${e.response!.data}');
        }
      }
      return _handleDioError(e);
    }
  }

  // Updated sensor configuration endpoint to match your Node.js server
  Future<ApiResponse<SensorConfiguration>> updateSensorConfiguration(
    String sensorId,
    Map<String, dynamic> config,
  ) async {
    try {
      if (kDebugMode) {
        print('🔧 Updating sensor configuration for $sensorId');
        print('🔧 Config data: $config');
      }

      final response = await _dio.put(
        '/sensors/$sensorId/configuration',
        data: config,
      );

      if (kDebugMode) {
        print('✅ Sensor configuration updated successfully');
      }

      // For now, return a mock configuration since the endpoint might not return the full config
      final updatedConfig = SensorConfiguration(
        sensorId: sensorId,
        name: config['name'] ?? 'Updated Sensor',
        type: SensorType.gasDetector, // Default type
        location: config['location'] ?? 'Unknown',
        thresholds: {
          'warning': ThresholdConfig(
            warningMin: 0,
            warningMax: (config['threshold'] as num?)?.toDouble() ?? 50.0,
            criticalMin: 0,
            criticalMax:
                ((config['threshold'] as num?)?.toDouble() ?? 50.0) * 1.5,
          ),
        },
        latitude: 0.0,
        longitude: 0.0,
        isActive: true,
        lastCalibration: DateTime.now(),
      );

      return ApiResponse.success(updatedConfig, response.statusCode!);
    } on DioException catch (e) {
      if (kDebugMode) {
        print('❌ Failed to update sensor configuration: ${e.message}');
      }
      return _handleDioError(e);
    }
  }

  // Sensor-related API calls
  Future<ApiResponse<List<SensorReading>>> getSensorReadings({
    String? sensorId,
    DateTime? startTime,
    DateTime? endTime,
    int? limit,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (sensorId != null) queryParams['sensor_id'] = sensorId;
      if (startTime != null)
        queryParams['start_time'] = startTime.toIso8601String();
      if (endTime != null) queryParams['end_time'] = endTime.toIso8601String();
      if (limit != null) queryParams['limit'] = limit;

      final response = await _dio.get(
        '/sensors/readings',
        queryParameters: queryParams,
      );

      final readings = (response.data['readings'] as List)
          .map((json) => SensorReading.fromJson(json))
          .toList();

      return ApiResponse.success(readings, response.statusCode!);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<ApiResponse<List<SensorConfiguration>>>
  getSensorConfigurations() async {
    try {
      final response = await _dio.get('/sensors/configurations');

      final configs = (response.data['sensors'] as List)
          .map((json) => SensorConfiguration.fromJson(json))
          .toList();

      return ApiResponse.success(configs, response.statusCode!);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  // Alert-related API calls
  Future<ApiResponse<List<SensorAlert>>> getAlerts({
    AlertStatus? status,
    AlertPriority? priority,
    String? sensorId,
    int? limit,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status.name;
      if (priority != null) queryParams['priority'] = priority.name;
      if (sensorId != null) queryParams['sensor_id'] = sensorId;
      if (limit != null) queryParams['limit'] = limit;

      final response = await _dio.get('/alerts', queryParameters: queryParams);

      final alerts = (response.data['alerts'] as List)
          .map((json) => SensorAlert.fromJson(json))
          .toList();

      return ApiResponse.success(alerts, response.statusCode!);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<ApiResponse<SensorAlert>> acknowledgeAlert(
    String alertId,
    String userId,
    String? notes,
  ) async {
    try {
      final response = await _dio.put(
        // Changed to PUT to match your server
        '/alerts/$alertId/acknowledge',
        data: {
          'user_id': userId,
          'notes': notes,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      final alert = SensorAlert.fromJson(response.data['alert']);
      return ApiResponse.success(alert, response.statusCode!);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> getSystemStatus() async {
    try {
      final response = await _dio.get('/system/status');
      return ApiResponse.success(response.data, response.statusCode!);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  // Emergency operations
  Future<ApiResponse<Map<String, dynamic>>> triggerEmergencyStop(
    String reason,
    String userId,
  ) async {
    try {
      final response = await _dio.post(
        '/emergency/stop',
        data: {
          'reason': reason,
          'user_id': userId,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      return ApiResponse.success(response.data, response.statusCode!);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }
  // Post single sensor reading



  // Historical data export
  Future<ApiResponse<String>> exportHistoricalData({
    DateTime? startTime,
    DateTime? endTime,
    List<String>? sensorIds,
    String format = 'csv',
  }) async {
    try {
      final response = await _dio.post(
        '/export/historical-data',
        data: {
          'start_time': startTime?.toIso8601String(),
          'end_time': endTime?.toIso8601String(),
          'sensor_ids': sensorIds,
          'format': format,
        },
      );

      final downloadUrl = response.data['download_url'];
      return ApiResponse.success(downloadUrl, response.statusCode!);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }
  // Updated API client methods in your RestApiService

Future<ApiResponse<Map<String, dynamic>>> postSensorReading(Map<String, dynamic> sensorData) async {
  try {
    if (kDebugMode) {
      print('[API] Uploading sensor reading: ${jsonEncode(sensorData)}');
    }

    // Clean up the data - remove Flutter-specific fields
    final cleanData = Map<String, dynamic>.from(sensorData);
    cleanData.remove('offline_id');
    cleanData.remove('offline_timestamp');
    cleanData.remove('battery_level');  // Remove if not in your DB schema
    cleanData.remove('signal_strength'); // Remove if not in your DB schema

    // Ensure all required fields are present and properly typed
    cleanData['sensor_id'] = cleanData['sensor_id']?.toString() ?? '';
    cleanData['sensor_type'] = cleanData['sensor_type']?.toString() ?? 'gas_detector';
    cleanData['gas_level'] = double.tryParse(cleanData['gas_level']?.toString() ?? '0') ?? 0.0;
    cleanData['unit'] = cleanData['unit']?.toString() ?? '%LEL';
    cleanData['status'] = cleanData['status']?.toString() ?? 'online';
    
    // Ensure timestamp is in ISO format
    if (cleanData['timestamp'] is String) {
      try {
        final dt = DateTime.parse(cleanData['timestamp']);
        cleanData['timestamp'] = dt.toIso8601String();
      } catch (e) {
        cleanData['timestamp'] = DateTime.now().toIso8601String();
      }
    } else {
      cleanData['timestamp'] = DateTime.now().toIso8601String();
    }

    // Convert numeric fields to proper types
    if (cleanData['temperature'] != null) {
      cleanData['temperature'] = double.tryParse(cleanData['temperature'].toString());
    }
    if (cleanData['humidity'] != null) {
      cleanData['humidity'] = double.tryParse(cleanData['humidity'].toString());
    }
    if (cleanData['pressure'] != null) {
      cleanData['pressure'] = double.tryParse(cleanData['pressure'].toString());
    }
    if (cleanData['latitude'] != null) {
      cleanData['latitude'] = double.tryParse(cleanData['latitude'].toString());
    }
    if (cleanData['longitude'] != null) {
      cleanData['longitude'] = double.tryParse(cleanData['longitude'].toString());
    }

    // Wrap the single reading in a readings array as expected by the API
    final payload = {
      'readings': [cleanData]
    };

    if (kDebugMode) {
      print('[API] Final payload: ${jsonEncode(payload)}');
    }

    final response = await _dio.post(
      '/sensors/readings',
      data: payload,
    );

    if (kDebugMode) {
      print('[API] ✅ Sensor reading uploaded successfully');
      print('[API] Response: ${response.data}');
    }

    return ApiResponse.success(response.data, response.statusCode!);
  } catch (e) {
    print('[API] ❌ Failed to upload single sensor reading: $e');
    if (e is DioException && e.response != null) {
      print('[API] Response status: ${e.response?.statusCode}');
      print('[API] Response data: ${e.response?.data}');
    }
    return ApiResponse.error((e is DioException) ? _handleDioError(e).error! : e.toString(), 500);
  }
}

// Updated batch sync method
Future<ApiResponse<Map<String, dynamic>>> syncOfflineData(List<Map<String, dynamic>> offlineData) async {
  try {
    if (kDebugMode) {
      print('[API] Syncing ${offlineData.length} offline data items...');
    }

    // Clean up each reading
    final cleanedReadings = offlineData.map((data) {
      final cleanData = Map<String, dynamic>.from(data);
      
      // Remove Flutter-specific fields
      cleanData.remove('offline_id');
      cleanData.remove('offline_timestamp');
      cleanData.remove('battery_level');
      cleanData.remove('signal_strength');

      // Ensure required fields
      cleanData['sensor_id'] = cleanData['sensor_id']?.toString() ?? '';
      cleanData['sensor_type'] = cleanData['sensor_type']?.toString() ?? 'gas_detector';
      cleanData['gas_level'] = double.tryParse(cleanData['gas_level']?.toString() ?? '0') ?? 0.0;
      cleanData['unit'] = cleanData['unit']?.toString() ?? '%LEL';
      cleanData['status'] = cleanData['status']?.toString() ?? 'online';
      
      // Ensure timestamp is properly formatted
      if (cleanData['timestamp'] is String) {
        try {
          final dt = DateTime.parse(cleanData['timestamp']);
          cleanData['timestamp'] = dt.toIso8601String();
        } catch (e) {
          cleanData['timestamp'] = DateTime.now().toIso8601String();
        }
      } else {
        cleanData['timestamp'] = DateTime.now().toIso8601String();
      }

      return cleanData;
    }).toList();

    final payload = {
      'readings': cleanedReadings
    };

    if (kDebugMode) {
      print('[API] Syncing payload sample: ${jsonEncode(cleanedReadings.take(2).toList())}');
    }

    final response = await _dio.post(
      '/sensors/readings',
      data: payload,
    );

    if (kDebugMode) {
      print('[API] ✅ Offline data synced successfully');
      print('[API] Response: ${response.data}');
    }

    return ApiResponse.success(response.data, response.statusCode!);
  } catch (e) {
    print('[API] ❌ Failed to sync offline data: $e');
    if (e is DioException && e.response != null) {
      print('[API] Response status: ${e.response?.statusCode}');
      print('[API] Response data: ${e.response?.data}');
    }
    return ApiResponse.error((e is DioException) ? _handleDioError(e).error! : e.toString(), 500);
  }
}

  ApiResponse<T> _handleDioError<T>(DioException error) {
    String errorMessage;
    int statusCode = 0;

    if (error.response != null) {
      statusCode = error.response!.statusCode ?? 0;

      switch (statusCode) {
        case 400:
          errorMessage =
              'Bad request: ${error.response!.data['message'] ?? 'Invalid request'}';
          break;
        case 401:
          errorMessage = 'Unauthorized: Please login again';
          break;
        case 403:
          errorMessage =
              'Forbidden: You don\'t have permission to access this resource';
          break;
        case 404:
          errorMessage = 'Not found: The requested resource was not found';
          break;
        case 500:
          errorMessage = 'Server error: Please try again later';
          break;
        default:
          errorMessage = error.response!.data['message'] ?? 'Request failed';
      }
    } else if (error.type == DioExceptionType.connectionTimeout) {
      errorMessage =
          'Connection timeout: Please check your internet connection';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      errorMessage = 'Receive timeout: Server is taking too long to respond';
    } else if (error.type == DioExceptionType.connectionError) {
      if (_isLocalDevelopment) {
        errorMessage =
            'Cannot connect to local server. Make sure your Node.js server is running on localhost:3000';
      } else {
        errorMessage =
            'Connection error: Please check your internet connection';
      }
    } else {
      errorMessage = 'Network error: ${error.message}';
    }

    return ApiResponse.error(errorMessage, statusCode);
  }

  void dispose() {
    _dio.close();
  }
}

@riverpod
RestApiService restApiService(Ref ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  final service = RestApiService(
    secureStorage,
    ref.watch(connectivityProvider),
  );

  // Updated base URL to match your server
  service.initialize('http://192.168.0.222:3000/api/');

  ref.onDispose(() {
    service.dispose();
  });

  return service;
}
