import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/core/error/exception.dart';
import 'package:monitor/core/network/network_info.dart' hide networkInfoProvider;
import 'package:monitor/core/provider/provider.dart';
import 'package:monitor/features/auth/auth_repository.dart';
import 'package:monitor/features/auth/auth_result.dart';
import 'package:monitor/features/auth/datasources/auth_local_datasource.dart';
import 'package:monitor/features/auth/datasources/auth_remote_datasource.dart';

import 'package:monitor/features/auth/user.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';


part 'auth_repository_impl.g.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  AuthRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
  );

  @override
  Future<AuthResult> login(String username, String password) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _remoteDataSource.login({
          'username': username,
          'password': password,
        });
        
        // Cache the auth result
        await _localDataSource.cacheAuthResult(response);
        
        return response.toEntity();
      } catch (e) {
        throw ServerException('Login failed: ${e.toString()}');
      }
    } else {
      throw const NetworkException('No internet connection');
    }
  }

  @override
  Future<AuthResult> refreshToken(String refreshToken) async {
    if (await _networkInfo.isConnected) {
      try {
        final response = await _remoteDataSource.refreshToken({
          'refreshToken': refreshToken,
        });
        
        await _localDataSource.cacheAuthResult(response);
        return response.toEntity();
      } catch (e) {
        throw ServerException('Token refresh failed: ${e.toString()}');
      }
    } else {
      throw const NetworkException('No internet connection');
    }
  }

  @override
  Future<void> logout() async {
    try {
      if (await _networkInfo.isConnected) {
        await _remoteDataSource.logout();
      }
    } finally {
      // Always clear local data, even if remote logout fails
      await _localDataSource.clearAuthData();
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    // First check local cache
    final cachedUser = await _localDataSource.getCachedUser();
    
    if (cachedUser != null && !await _localDataSource.isTokenExpired()) {
      return cachedUser.toEntity();
    }
    
    // If no valid cached user, try to refresh token
    final refreshToken = await _localDataSource.getRefreshToken();
    if (refreshToken != null) {
      try {
        final authResult = await this.refreshToken(refreshToken);
        return authResult.user;
      } catch (e) {
        // Refresh failed, user needs to login again
        await _localDataSource.clearAuthData();
        return null;
      }
    }
    
    return null;
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _localDataSource.getAccessToken();
    final isExpired = await _localDataSource.isTokenExpired();
    return token != null && !isExpired;
  }

  @override
  Stream<User?> watchAuthState() async* {
    // Initial state
    yield await getCurrentUser();
    
    // Listen to storage changes (simplified - you might want to use a proper stream)
    // This would typically involve listening to SharedPreferences changes
  }
}

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(authLocalDataSourceProvider),
    ref.watch(networkInfoProvider),
  );
}
