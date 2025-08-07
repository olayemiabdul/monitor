import 'package:monitor/features/auth/auth_result.dart';
import 'package:monitor/features/auth/user.dart';

abstract class AuthRepository {
  Future<AuthResult> login(String username, String password);
  Future<AuthResult> refreshToken(String refreshToken);
  Future<void> logout();
  Future<User?> getCurrentUser();
  Future<bool> isAuthenticated();
  Stream<User?> watchAuthState();
}