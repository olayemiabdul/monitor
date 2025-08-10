import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:msal_auth/msal_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'package:monitor/features/auth/user.dart' as app_user;
import 'package:monitor/config/environment.dart';

part 'msal_auth_provider.g.dart';

@riverpod
class MsalAuthNotifier extends _$MsalAuthNotifier {
  late final SharedPreferences _prefs;
  PublicClientApplication? publicClientApplication;
  MultipleAccountPca? multipleAccountPca;

  final scopes = [
    'https://graph.microsoft.com/user.read',
    'openid',
    'profile',
    'email',
  ];

  @override
  AsyncValue<app_user.User?> build() {
    _initializeAuth();
    return const AsyncValue.loading();
  }

  Future<void> _initializeAuth() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      
      // Initialize MSAL
      await _createPublicClientApplication();
      
      // Check if there are any accounts
      final accounts = await getAccounts();
      
      // Check for a cached active user
      final cachedUser = await _getCachedUser();
      if (cachedUser != null && accounts.isNotEmpty) {
        // Find the matching account
        final matchingAccount = accounts.firstWhere(
          (account) => account.id == cachedUser.id,
          orElse: () => accounts.first,
        );
        
        // Try silent token acquisition to validate cached credentials
        final (result, error) = await acquireTokenSilent(
          identifier: matchingAccount.id,
        );
        
        if (result != null) {
          state = AsyncValue.data(cachedUser);
          return;
        } else if (error != null) {
          log('Silent token acquisition failed: ${error.message}');
          await _clearCache();
        }
      }
      
      state = const AsyncValue.data(null);
    } catch (e) {
      log('Failed to initialize auth: $e');
      state = AsyncValue.error('Failed to initialize auth: $e', StackTrace.current);
    }
  }

  Future<void> _createPublicClientApplication() async {
    final androidConfig = AndroidConfig(
      configFilePath: 'assets/msal_config.json',
      redirectUri: EnvironmentConfig.aadAndroidRedirectUri,
    );

    final appleConfig = AppleConfig(
      authority: EnvironmentConfig.aadAuthority,
      authorityType: AuthorityType.aad,
      broker: Broker.msAuthenticator,
    );

    try {
      multipleAccountPca = await MultipleAccountPca.create(
        clientId: EnvironmentConfig.aadClientId,
        androidConfig: androidConfig,
        appleConfig: appleConfig,
      );
      publicClientApplication = multipleAccountPca;
    } on MsalException catch (e) {
      log('Create public client application failed => $e');
      rethrow;
    }
  }

  // Get all available accounts
  Future<List<Account>> getAccounts() async {
    try {
      final accounts = await multipleAccountPca?.getAccounts() ?? [];
      log('Available accounts: ${accounts.length}');
      return accounts;
    } catch (e) {
      log('Failed to get accounts: $e');
      return [];
    }
  }

  // Sign in with Microsoft (interactive)
  Future<void> signInWithMicrosoft({String? loginHint}) async {
    state = const AsyncValue.loading();
    
    try {
      final (result, error) = await acquireToken(loginHint: loginHint);
      
      if (error != null) {
        throw Exception('Microsoft sign-in failed: ${error.message}');
      }
      
      if (result != null && result.account != null) {
        final user = await _createUserFromMsalAccount(result.account!);
        await _cacheUser(user);
        await _cacheTokens(result);
        state = AsyncValue.data(user);
      } else {
        throw Exception('No account information received from Microsoft');
      }
    } catch (e) {
      state = AsyncValue.error(e.toString(), StackTrace.current);
    }
  }

  // Switch between existing accounts
  Future<void> switchAccount(Account account) async {
    state = const AsyncValue.loading();
    
    try {
      final (result, error) = await acquireTokenSilent(
        identifier: account.id,
      );
      
      if (error != null) {
        // If silent fails, try interactive
        final (interactiveResult, interactiveError) = await acquireToken(
          loginHint: account.username,
        );
        
        if (interactiveError != null) {
          throw Exception('Failed to switch account: ${interactiveError.message}');
        }
        
        if (interactiveResult != null && interactiveResult.account != null) {
          final user = await _createUserFromMsalAccount(interactiveResult.account!);
          await _cacheUser(user);
          await _cacheTokens(interactiveResult);
          state = AsyncValue.data(user);
        }
      } else if (result != null && result.account != null) {
        final user = await _createUserFromMsalAccount(result.account!);
        await _cacheUser(user);
        await _cacheTokens(result);
        state = AsyncValue.data(user);
      }
    } catch (e) {
      state = AsyncValue.error(e.toString(), StackTrace.current);
    }
  }

  // Remove a specific account
  Future<void> removeAccount(Account account) async {
    try {
      await multipleAccountPca?.removeAccount(identifier: account.id);
      
      // If this was the current user, clear the state
      if (state.value?.id == account.id) {
        await _clearCache();
        state = const AsyncValue.data(null);
      }
      
      log('Account removed: ${account.username}');
    } catch (e) {
      log('Failed to remove account: $e');
      throw Exception('Failed to remove account: $e');
    }
  }

  Future<(AuthenticationResult?, MsalException?)> acquireToken({
    String? loginHint,
    Prompt prompt = Prompt.whenRequired,
    String? authority,
  }) async {
    try {
      final result = await publicClientApplication?.acquireToken(
        scopes: scopes,
        loginHint: loginHint,
        prompt: prompt,
        authority: authority,
      );
      log('Acquire token => ${result?.toJson()}');
      return (result, null);
    } on MsalException catch (e) {
      log('Acquire token failed => $e');
      return (null, e);
    }
  }

  Future<(AuthenticationResult?, MsalException?)> acquireTokenSilent({
    String? identifier,
    String? authority,
  }) async {
    try {
      final result = await publicClientApplication?.acquireTokenSilent(
        scopes: scopes,
        identifier: identifier,
        authority: authority,
      );
      log('Acquire token silent => ${result?.toJson()}');
      return (result, null);
    } on MsalException catch (e) {
      log('Acquire token silent failed => $e');

      // Handle account mismatch by clearing cache
      if (e.message == 'current_account_mismatch') {
        log('Account mismatch detected, clearing cache');
        await _clearCache();
        state = const AsyncValue.data(null);
        return (null, e);
      }

      if (e is MsalUiRequiredException) {
        return acquireToken(authority: authority);
      }
      return (null, e);
    }
  }

  // Sign out current user only
  Future<void> signOut() async {
    try {
      final currentUser = state.value;
      if (currentUser != null) {
        // Find the account for current user
        final accounts = await getAccounts();
        final account = accounts.firstWhere(
          (acc) => acc.id == currentUser.id,
          orElse: () => throw Exception('Account not found'),
        );
        
        // Remove the specific account
        await removeAccount(account);
      }
      
      await _clearCache();
      state = const AsyncValue.data(null);
      log('Successfully signed out current user');
    } catch (e) {
      log('Sign out failed: $e');
      // Even if removal fails, clear local cache
      await _clearCache();
      state = const AsyncValue.data(null);
    }
  }

  // Sign out all accounts
  Future<void> signOutAll() async {
    try {
      final accounts = await getAccounts();
      for (final account in accounts) {
        await multipleAccountPca?.removeAccount(identifier:  account.id);
      }
      
      await _clearCache();
      state = const AsyncValue.data(null);
      log('Successfully signed out all users');
    } catch (e) {
      log('Sign out all failed: $e');
      await _clearCache();
      state = const AsyncValue.data(null);
    }
  }

  Future<app_user.User> _createUserFromMsalAccount(Account account) async {
    return app_user.User(
      id: account.id ?? '',
      username: account.username ?? '',
      email: account.username ?? '',
      fullName: account.name ?? '',
      role: app_user.UserRole.admin,
      permissions: _getDefaultPermissions(app_user.UserRole.admin),
      isActive: true,
      lastLoginAt: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  List<app_user.Permission> _getDefaultPermissions(app_user.UserRole role) {
    switch (role) {
      case app_user.UserRole.admin:
        return app_user.Permission.values;
      case app_user.UserRole.supervisor:
        return [
          app_user.Permission.viewDashboard,
          app_user.Permission.viewAlerts,
          app_user.Permission.acknowledgeAlerts,
          app_user.Permission.viewSensors,
          app_user.Permission.configureSensors,
          app_user.Permission.emergencyStop,
        ];
      case app_user.UserRole.operator:
        return [
          app_user.Permission.viewDashboard,
          app_user.Permission.viewAlerts,
          app_user.Permission.acknowledgeAlerts,
          app_user.Permission.viewSensors,
          app_user.Permission.emergencyStop,
        ];
      case app_user.UserRole.viewer:
        return [
          app_user.Permission.viewDashboard,
          app_user.Permission.viewAlerts,
          app_user.Permission.viewSensors,
        ];
    }
  }

  // Cache management for offline support
  Future<void> _cacheUser(app_user.User user) async {
    final userJson = jsonEncode({
      'id': user.id,
      'username': user.username,
      'email': user.email,
      'fullName': user.fullName,
      'role': user.role.name,
      'permissions': user.permissions.map((p) => p.name).toList(),
      'isActive': user.isActive,
      'lastLoginAt': user.lastLoginAt?.millisecondsSinceEpoch,
      'createdAt': user.createdAt?.millisecondsSinceEpoch,
    });
    
    await _prefs.setString('cached_user', userJson);
    await _prefs.setInt('cache_timestamp', DateTime.now().millisecondsSinceEpoch);
  }

  Future<app_user.User?> _getCachedUser() async {
    final userJson = _prefs.getString('cached_user');
    final cacheTimestamp = _prefs.getInt('cache_timestamp');
    
    if (userJson == null || cacheTimestamp == null) return null;
    
    // Check if cache is still valid (e.g., within 24 hours)
    final cacheAge = DateTime.now().millisecondsSinceEpoch - cacheTimestamp;
    const maxCacheAge = 24 * 60 * 60 * 1000; // 24 hours in milliseconds
    
    if (cacheAge > maxCacheAge) {
      await _clearCache();
      return null;
    }
    
    try {
      final userData = jsonDecode(userJson) as Map<String, dynamic>;
      
      return app_user.User(
        id: userData['id'] ?? '',
        username: userData['username'] ?? '',
        email: userData['email'] ?? '',
        fullName: userData['fullName'] ?? '',
        role: app_user.UserRole.values.firstWhere(
          (r) => r.name == userData['role'],
          orElse: () => app_user.UserRole.admin,
        ),
        permissions: (userData['permissions'] as List<dynamic>?)
            ?.map((p) => app_user.Permission.values.firstWhere(
                  (perm) => perm.name == p,
                  orElse: () => app_user.Permission.viewDashboard,
                ))
            .toList() ?? [],
        isActive: userData['isActive'] ?? true,
        lastLoginAt: userData['lastLoginAt'] != null 
            ? DateTime.fromMillisecondsSinceEpoch(userData['lastLoginAt'])
            : null,
        createdAt: userData['createdAt'] != null 
            ? DateTime.fromMillisecondsSinceEpoch(userData['createdAt'])
            : null,
      );
    } catch (e) {
      log('Failed to parse cached user: $e');
      await _clearCache();
      return null;
    }
  }

  Future<void> _cacheTokens(AuthenticationResult result) async {
    if (result.accessToken != null) {
      await _prefs.setString('access_token', result.accessToken!);
    }
    if (result.expiresOn != null) {
      await _prefs.setInt('token_expires_at', result.expiresOn!.millisecondsSinceEpoch);
    }
  }

  Future<void> _clearCache() async {
    await _prefs.remove('cached_user');
    await _prefs.remove('cache_timestamp');
    await _prefs.remove('access_token');
    await _prefs.remove('token_expires_at');
  }

  // Check if user is authenticated (useful for offline scenarios)
  bool get isAuthenticated => state.value != null;
  
  // Get current user (useful for offline scenarios)
  app_user.User? get currentUser => state.value;

  // Get available Microsoft accounts for UI
  Future<List<app_user.User>> getAvailableAccounts() async {
    try {
      final accounts = await getAccounts();
      final users = <app_user.User>[];
      
      for (final account in accounts) {
        final user = await _createUserFromMsalAccount(account);
        users.add(user);
      }
      
      return users;
    } catch (e) {
      log('Failed to get available accounts: $e');
      return [];
    }
  }
}

// Convenience provider for auth state
@riverpod
AsyncValue<app_user.User?> msalAuthProvider(Ref ref) {
  return ref.watch(msalAuthNotifierProvider);
}