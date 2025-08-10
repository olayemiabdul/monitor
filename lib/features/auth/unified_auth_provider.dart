import 'dart:developer';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/features/auth/auth_microsoft/msal_auth_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:monitor/features/auth/user.dart' as app_user;
import 'package:monitor/features/auth/firebase_auth_provider.dart';
import 'package:msal_auth/msal_auth.dart';

part 'unified_auth_provider.g.dart';

enum AuthProvider {
  firebase,
  microsoft,
}

@riverpod
class UnifiedAuthNotifier extends _$UnifiedAuthNotifier {
  AuthProvider? _currentAuthProvider;
  
  @override
  AsyncValue<app_user.User?> build() {
    log('🔄 UnifiedAuthNotifier build called');
    
    // Listen to both auth providers
    final firebaseAuth = ref.watch(firebaseAuthNotifierProvider);
    final msalAuth = ref.watch(msalAuthNotifierProvider);
    
    log('🔥 Firebase auth state: ${firebaseAuth.value?.email ?? 'null'}');
    log('🔷 MSAL auth state: ${msalAuth.value?.email ?? 'null'}');
    
    // Priority: Firebase first, then Microsoft
    if (firebaseAuth.value != null) {
      log('✅ Using Firebase authentication');
      _currentAuthProvider = AuthProvider.firebase;
      return firebaseAuth;
    } else if (msalAuth.value != null) {
      log('✅ Using Microsoft authentication');
      _currentAuthProvider = AuthProvider.microsoft;
      return msalAuth;
    }
    
    // Handle loading states
    if (firebaseAuth.isLoading || msalAuth.isLoading) {
      log('⏳ One or both providers are loading');
      return const AsyncValue.loading();
    }
    
    // Handle error states
    if (firebaseAuth.hasError) {
      log('❌ Firebase auth error: ${firebaseAuth.error}');
      return firebaseAuth;
    }
    if (msalAuth.hasError) {
      log('❌ MSAL auth error: ${msalAuth.error}');
      return msalAuth;
    }
    
    // No user authenticated
    log('🚫 No authenticated user found');
    _currentAuthProvider = null;
    return const AsyncValue.data(null);
  }

  // Firebase authentication methods
  Future<void> loginWithEmail(String email, String password) async {
    log('📧 Starting email login for: $email');
    try {
      await ref.read(firebaseAuthNotifierProvider.notifier).login(email, password);
      log('✅ Email login completed');
    } catch (error) {
      log('❌ Email login failed: $error');
      rethrow;
    }
  }

  Future<void> registerWithEmail(String email, String password, String fullName, app_user.UserRole role) async {
    log('📝 Starting email registration for: $email');
    try {
      await ref.read(firebaseAuthNotifierProvider.notifier).register(email, password, fullName, role);
      log('✅ Email registration completed');
    } catch (error) {
      log('❌ Email registration failed: $error');
      rethrow;
    }
  }

  // Microsoft authentication methods
  Future<void> loginWithMicrosoft({String? loginHint}) async {
    log('🚀 Starting Microsoft login...');
    
    try {
      // Trigger the Microsoft sign-in
      await ref.read(msalAuthNotifierProvider.notifier).signInWithMicrosoft(loginHint: loginHint);
      
      log('🔄 Microsoft login method completed, waiting for state update...');
      
      // Wait a bit for the provider to update its state
      await Future.delayed(const Duration(milliseconds: 300));
      
      // Force a state refresh by reading the current MSAL state
      final msalState = ref.read(msalAuthNotifierProvider);
      log('📱 MSAL state after login: ${msalState.value?.email ?? 'null'}');
      
      if (msalState.value != null) {
        log('✅ Microsoft login successful, user: ${msalState.value!.email}');
        _currentAuthProvider = AuthProvider.microsoft;
        
        // Force a rebuild of this provider to pick up the new state
        ref.invalidateSelf();
      } else {
        log('❌ Microsoft login completed but no user found in state');
        throw Exception('Microsoft authentication completed but user information is not available');
      }
      
    } catch (error) {
      log('💥 Microsoft login error: $error');
      rethrow;
    }
  }

  // Switch between Microsoft accounts
  Future<void> switchMicrosoftAccount(Account account) async {
    log('🔄 Switching Microsoft account to: ${account.username}');
    try {
      await ref.read(msalAuthNotifierProvider.notifier).switchAccount(account);
      _currentAuthProvider = AuthProvider.microsoft;
      log('✅ Successfully switched Microsoft account');
    } catch (error) {
      log('❌ Failed to switch Microsoft account: $error');
      rethrow;
    }
  }

  // Get available Microsoft accounts
  Future<List<app_user.User>> getAvailableMicrosoftAccounts() async {
    log('📋 Getting available Microsoft accounts');
    try {
      final accounts = await ref.read(msalAuthNotifierProvider.notifier).getAvailableAccounts();
      log('✅ Found ${accounts.length} available Microsoft accounts');
      return accounts;
    } catch (error) {
      log('❌ Failed to get available Microsoft accounts: $error');
      rethrow;
    }
  }

  // Remove a specific Microsoft account
  Future<void> removeMicrosoftAccount(Account account) async {
    log('🗑️ Removing Microsoft account: ${account.username}');
    try {
      await ref.read(msalAuthNotifierProvider.notifier).removeAccount(account);
      if (_currentAuthProvider == AuthProvider.microsoft) {
        _currentAuthProvider = null;
      }
      log('✅ Successfully removed Microsoft account');
    } catch (error) {
      log('❌ Failed to remove Microsoft account: $error');
      rethrow;
    }
  }

  // Unified logout (current user only)
  Future<void> logout() async {
    log('🚪 Starting logout for provider: $_currentAuthProvider');
    
    try {
      switch (_currentAuthProvider) {
        case AuthProvider.firebase:
          await ref.read(firebaseAuthNotifierProvider.notifier).logout();
          break;
        case AuthProvider.microsoft:
          await ref.read(msalAuthNotifierProvider.notifier).signOut();
          break;
        case null:
          log('⚠️ No active provider, trying both');
          // No active provider, but try both just in case
          await ref.read(firebaseAuthNotifierProvider.notifier).logout();
          await ref.read(msalAuthNotifierProvider.notifier).signOut();
          break;
      }
      _currentAuthProvider = null;
      log('✅ Logout completed');
    } catch (error) {
      log('❌ Logout failed: $error');
      // Reset the provider anyway
      _currentAuthProvider = null;
      rethrow;
    }
  }

  // Logout all Microsoft accounts
  Future<void> logoutAllMicrosoftAccounts() async {
    log('🚪 Logging out all Microsoft accounts');
    try {
      await ref.read(msalAuthNotifierProvider.notifier).signOutAll();
      if (_currentAuthProvider == AuthProvider.microsoft) {
        _currentAuthProvider = null;
      }
      log('✅ Successfully logged out all Microsoft accounts');
    } catch (error) {
      log('❌ Failed to logout all Microsoft accounts: $error');
      rethrow;
    }
  }

  // Get current authentication provider
  AuthProvider? get currentAuthProvider => _currentAuthProvider;
  
  // Check if user is authenticated with any provider
  bool get isAuthenticated {
    final result = state.value != null;
    log('🔐 isAuthenticated: $result');
    return result;
  }
  
  // Get current user
  app_user.User? get currentUser {
    final user = state.value;
    log('👤 currentUser: ${user?.email ?? 'null'}');
    return user;
  }

  // Method to force refresh the auth state
  void refreshAuthState() {
    log('🔄 Force refreshing auth state');
    ref.invalidateSelf();
  }

  // Debug method to check current state
  void debugAuthState() {
    final firebaseAuth = ref.read(firebaseAuthNotifierProvider);
    final msalAuth = ref.read(msalAuthNotifierProvider);
    
    log('=== AUTH STATE DEBUG ===');
    log('Current provider: $_currentAuthProvider');
    log('Unified state: ${state.value?.email ?? 'null'}');
    log('Firebase state: ${firebaseAuth.value?.email ?? 'null'}');
    log('MSAL state: ${msalAuth.value?.email ?? 'null'}');
    log('========================');
  }
}

// Convenience provider for unified auth state
@riverpod
AsyncValue<app_user.User?> authProvider(Ref ref) {
  return ref.watch(unifiedAuthNotifierProvider);
}