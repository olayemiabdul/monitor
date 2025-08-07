import 'package:monitor/core/use_case/login_usecase.dart';
import 'package:monitor/core/use_case/get_current_user_usecase.dart';
import 'package:monitor/core/use_case/logout_usecase.dart';
import 'package:monitor/core/use_case/usecase.dart';
import 'package:monitor/features/auth/user.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_provider.g.dart';

@riverpod
class Auth extends _$Auth {
  @override
  Future<User?> build() async {
    final getCurrentUser = ref.watch(getCurrentUserUseCaseProvider);
    return await getCurrentUser(NoParams());
  }

  Future<void> login(String username, String password) async {
    state = const AsyncLoading();
    
    try {
      final loginUseCase = ref.read(loginUseCaseProvider);
      final authResult = await loginUseCase(LoginParams(
        username: username,
        password: password,
      ));
      
      state = AsyncData(authResult.user);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> logout() async {
    final logoutUseCase = ref.read(logoutUseCaseProvider);
    await logoutUseCase(NoParams());
    state = const AsyncData(null);
  }
}