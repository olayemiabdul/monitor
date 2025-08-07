import 'dart:convert';

import 'package:monitor/core/constant/key_storage.dart';
import 'package:monitor/core/storage/local_storage.dart';
import 'package:monitor/core/storage/secure_storage.dart';
import 'package:monitor/features/auth/model/auth_response_model.dart';
import 'package:monitor/features/auth/model/user_model.dart';

class AuthLocalDataSource {
  final SecureStorage _secureStorage;
  final LocalStorage _localStorage;

  AuthLocalDataSource(this._secureStorage, this._localStorage);

  Future<void> cacheAuthResult(AuthResponseModel authResponse) async {
    await _secureStorage.storeAuthToken(authResponse.accessToken);
    await _secureStorage.storeRefreshToken(authResponse.refreshToken);
    
    await _localStorage.setString(
      StorageKeys.cachedUser, 
      jsonEncode(authResponse.user.toJson())
    );
    
    await _localStorage.setString(
      StorageKeys.tokenExpiresAt,
      DateTime.now().add(Duration(seconds: authResponse.expiresIn)).toIso8601String()
    );
  }

  Future<String?> getAccessToken() async {
    return await _secureStorage.getAuthToken();
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.getRefreshToken();
  }

  Future<UserModel?> getCachedUser() async {
    final userJson = _localStorage.getString(StorageKeys.cachedUser);
    if (userJson != null) {
      return UserModel.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  Future<bool> isTokenExpired() async {
    final expiresAtString = _localStorage.getString(StorageKeys.tokenExpiresAt);
    if (expiresAtString == null) return true;
    
    final expiresAt = DateTime.parse(expiresAtString);
    return DateTime.now().isAfter(expiresAt);
  }

  Future<void> clearAuthData() async {
    await _secureStorage.clearAll();
    await _localStorage.remove(StorageKeys.cachedUser);
    await _localStorage.remove(StorageKeys.tokenExpiresAt);
  }
}