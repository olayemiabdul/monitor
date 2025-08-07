import 'package:monitor/core/error/exception.dart';
import 'package:monitor/core/use_case/usecase.dart';
import 'package:monitor/features/auth/auth_repository.dart';

import 'package:monitor/features/auth/auth_result.dart';
import 'package:monitor/features/auth/repositories/auth_repository_impl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart'; // <--- ADD THIS IMPORT

part 'login_usecase.g.dart';
part 'login_usecase.freezed.dart'; // <--- ADD THIS PART DECLARATION

class LoginUseCase implements UseCase<AuthResult, LoginParams> {
  final AuthRepository _repository;
  
  LoginUseCase(this._repository);
  
  @override
  Future<AuthResult> call(LoginParams params) async {
    // Validate credentials format
    if (params.username.isEmpty || params.password.isEmpty) {
      throw const ValidationException('Username and password are required');
    }
    
    if (params.password.length < 8) {
      throw const ValidationException('Password must be at least 8 characters');
    }
    
    return await _repository.login(params.username, params.password);
  }
}

@freezed
abstract class LoginParams with _$LoginParams {
  const factory LoginParams({
    required String username,
    required String password,
  }) = _LoginParams;
}

@riverpod
LoginUseCase loginUseCase(LoginUseCaseRef ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
}
