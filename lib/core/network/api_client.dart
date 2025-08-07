// import 'package:monitor/core/network/network_model/alert_model.dart';
// import 'package:monitor/core/network/network_model/sensor_model.dart';
// import 'package:monitor/core/network/network_model/sensor_reading.dart' hide SensorReading;
// import 'package:retrofit/retrofit.dart';
// import 'package:dio/dio.dart';

// part 'api_client.g.dart';

// @RestApi()
// abstract class ApiClient {
//   factory ApiClient(Dio dio) = _ApiClient;

//   // Gas monitoring endpoints
//   @GET('/sensors')
//   Future<List<SensorReading>> getSensors();

//   @GET('/alerts')
//   Future<List<AlertData>> getAlerts();

//   @POST('/alerts/{id}/acknowledge')
//   Future<void> acknowledgeAlert(@Path('id') String alertId);

//   // Real-time data stream
//   @GET('/sensors/{id}/stream')
//   Stream<SensorReading> getSensorStream(@Path('id') String sensorId);
// }

import 'dart:async';

import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/core/network/network_model/sensor_model.dart';
import 'package:monitor/core/provider/provider.dart';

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

 RestApiService(this._secureStorage, this._connectivity) : _dio = Dio() {
    _setupInterceptors();
  }

  void initialize(String baseUrl) {
    _baseUrl = baseUrl;
    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.options.sendTimeout = const Duration(seconds: 30);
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

          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (error, handler) async {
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
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        logPrint: (object) => print('[API] $object'),
      ),
    );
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

  Future<ApiResponse<SensorConfiguration>> updateSensorConfiguration(
    String sensorId,
    Map<String, dynamic> config,
  ) async {
    try {
      final response = await _dio.put(
        '/sensors/$sensorId/configuration',
        data: config,
      );

      final updatedConfig = SensorConfiguration.fromJson(
        response.data['sensor'],
      );
      return ApiResponse.success(updatedConfig, response.statusCode!);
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
      final response = await _dio.post(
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

  // Data synchronization
  Future<ApiResponse<Map<String, dynamic>>> syncOfflineData(
    List<Map<String, dynamic>> offlineData,
  ) async {
    try {
      final response = await _dio.post(
        '/sync/offline-data',
        data: {
          'data': offlineData,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      return ApiResponse.success(response.data, response.statusCode!);
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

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

  // Health check
  Future<ApiResponse<Map<String, dynamic>>> healthCheck() async {
    try {
      final response = await _dio.get('/health');
      return ApiResponse.success(response.data, response.statusCode!);
    } on DioException catch (e) {
      return _handleDioError(e);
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
      errorMessage = 'Connection error: Please check your internet connection';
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
  final service = RestApiService(secureStorage, ref.watch(connectivityProvider));

  ref.onDispose(() {
    service.dispose();
  });

  return service;
}
