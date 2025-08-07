import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:monitor/core/constant/api_constant.dart';
import 'package:monitor/core/network/dio_services.dart';


class SecureDioClient {
  static Dio createSecureDio() {
    final dio = Dio();
    
    dio.options = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-Version': '1.0',
        'X-Client-Platform': 'mobile',
      },
    );

    // Add security interceptors
    dio.interceptors.add(AuthenticationInterceptor());
    dio.interceptors.add(EncryptionInterceptor());
    dio.interceptors.add(SecurityHeadersInterceptor());
    dio.interceptors.add(RateLimitInterceptor());
    
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: false, // Don't log auth headers
      ));
    }

    return dio;
  }
}

