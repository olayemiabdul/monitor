import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:monitor/core/constant/api_constant.dart';
import 'package:monitor/core/logging/error_logger.dart';
import 'package:monitor/core/security/encryption_service.dart';


class DioClient {
  static Dio createDio() {
    final dio = Dio();
    
    dio.options = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    
    // Add interceptors
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: true,
      ));
    }
    
    dio.interceptors.add(AuthenticationInterceptor());
    dio.interceptors.add(ErrorInterceptor());
    
    return dio;
  }
}

class AuthenticationInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Add authentication token
    final token = await _getAuthToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
  
  Future<String?> _getAuthToken() async {
    // Implement token retrieval logic
    return null;
  }
}

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger().logError('API Error: ${err.message}', err);
    handler.next(err);
  }
}

class SecurityHeadersInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add security headers
    options.headers.addAll({
      'X-Requested-With': 'XMLHttpRequest',
      'X-Frame-Options': 'DENY',
      'X-Content-Type-Options': 'nosniff',
      'X-Request-ID': DateTime.now().millisecondsSinceEpoch.toString(),
    });
    
    handler.next(options);
  }
}

class EncryptionInterceptor extends Interceptor {
  final EncryptionService _encryptionService = EncryptionService();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Encrypt sensitive data in request body
    if (options.data != null && _shouldEncrypt(options.path)) {
      if (options.data is Map<String, dynamic>) {
        options.data = _encryptionService.encryptJson(options.data);
      }
    }
    
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Decrypt response data if needed
    if (response.data != null && response.data is Map<String, dynamic>) {
      final data = response.data as Map<String, dynamic>;
      if (data.containsKey('encrypted_data')) {
        try {
          response.data = _encryptionService.decryptJson(data['encrypted_data']);
        } catch (e) {
          // Handle decryption error
          print('Decryption failed: $e');
        }
      }
    }
    
    handler.next(response);
  }

  bool _shouldEncrypt(String path) {
    // Define which endpoints should use encryption
    const sensitiveEndpoints = ['/auth/login', '/sensors/configure', '/users'];
    return sensitiveEndpoints.any((endpoint) => path.contains(endpoint));
  }
}

class RateLimitInterceptor extends Interceptor {
  final Map<String, DateTime> _lastRequestTimes = {};
  static const Duration _minInterval = Duration(milliseconds: 100);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final endpoint = options.path;
    final now = DateTime.now();
    
    if (_lastRequestTimes.containsKey(endpoint)) {
      final lastRequest = _lastRequestTimes[endpoint]!;
      final timeSinceLastRequest = now.difference(lastRequest);
      
      if (timeSinceLastRequest < _minInterval) {
        handler.reject(DioException(
          requestOptions: options,
          error: 'Rate limit exceeded',
          type: DioExceptionType.cancel,
        ));
        return;
      }
    }
    
    _lastRequestTimes[endpoint] = now;
    handler.next(options);
  }
}
