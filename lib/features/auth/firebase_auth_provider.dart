import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitor/features/auth/user.dart' as app_user;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firebase_auth_provider.g.dart';

@riverpod
class FirebaseAuthNotifier extends _$FirebaseAuthNotifier {
  late final firebase_auth.FirebaseAuth _firebaseAuth;
  late final FirebaseFirestore _firestore;

  @override
  AsyncValue<app_user.User?> build() {
    _firebaseAuth = firebase_auth.FirebaseAuth.instance;
    _firestore = FirebaseFirestore.instance;
    
    // Listen to auth state changes
    _firebaseAuth.authStateChanges().listen((firebase_auth.User? user) {
      if (user != null) {
        _loadUserProfile(user);
      } else {
        state = const AsyncValue.data(null);
      }
    });

    // Return initial state
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser != null) {
      _loadUserProfile(currentUser);
      return const AsyncValue.loading();
    }
    
    return const AsyncValue.data(null);
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user != null) {
        await _loadUserProfile(credential.user!);
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      String errorMessage = _getAuthErrorMessage(e.code);
      state = AsyncValue.error(errorMessage, StackTrace.current);
    } catch (e) {
      state = AsyncValue.error('Login failed: ${e.toString()}', StackTrace.current);
    }
  }

  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error('Logout failed: ${e.toString()}', StackTrace.current);
    }
  }

  Future<void> register(String email, String password, String fullName, app_user.UserRole role) async {
    state = const AsyncValue.loading();
    
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user != null) {
        // Create user profile in Firestore
        await _createUserProfile(credential.user!, fullName, role);
        await _loadUserProfile(credential.user!);
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      String errorMessage = _getAuthErrorMessage(e.code);
      state = AsyncValue.error(errorMessage, StackTrace.current);
    } catch (e) {
      state = AsyncValue.error('Registration failed: ${e.toString()}', StackTrace.current);
    }
  }

  Future<void> _createUserProfile(firebase_auth.User firebaseUser, String fullName, app_user.UserRole role) async {
    final userDoc = _firestore.collection('users').doc(firebaseUser.uid);
    
    final permissions = _getDefaultPermissions(role);
    
    await userDoc.set({
      'id': firebaseUser.uid,
      'username': firebaseUser.email?.split('@').first ?? '',
      'email': firebaseUser.email ?? '',
      'fullName': fullName,
      'role': role.name,
      'permissions': permissions.map((p) => p.name).toList(),
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'lastLoginAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _loadUserProfile(firebase_auth.User firebaseUser) async {
    try {
      final userDoc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      
      if (userDoc.exists) {
        final data = userDoc.data()!;
        final user = app_user.User(
          id: firebaseUser.uid,
          username: data['username'] ?? '',
          email: data['email'] ?? '',
          fullName: data['fullName'] ?? '',
          role: app_user.UserRole.values.firstWhere(
            (r) => r.name == data['role'],
            orElse: () => app_user.UserRole.viewer,
          ),
          permissions: (data['permissions'] as List<dynamic>?)
              ?.map((p) => app_user.Permission.values.firstWhere(
                    (perm) => perm.name == p,
                    orElse: () => app_user.Permission.viewDashboard,
                  ))
              .toList() ?? [],
          isActive: data['isActive'] ?? true,
          lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
          createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
        );
        
        // Update last login
        await _firestore.collection('users').doc(firebaseUser.uid).update({
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
        
        state = AsyncValue.data(user);
      } else {
        // User document doesn't exist, create it with default values
        await _createUserProfile(firebaseUser, firebaseUser.displayName ?? '', app_user.UserRole.viewer);
        await _loadUserProfile(firebaseUser);
      }
    } catch (e) {
      state = AsyncValue.error('Failed to load user profile: ${e.toString()}', StackTrace.current);
    }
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

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

// Convenience provider for auth state
@riverpod
AsyncValue<app_user.User?> authProvider(Ref ref) {
  // This provider will automatically listen to FirebaseAuthNotifier
  // and provide the current user state.
  return ref.watch(firebaseAuthNotifierProvider); 
}