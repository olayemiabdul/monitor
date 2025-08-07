import 'package:monitor/core/use_case/usecase.dart';
import 'package:monitor/features/auth/auth_repository.dart';
import 'package:monitor/features/auth/repositories/auth_repository_impl.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'logout_usecase.g.dart';

class LogoutUseCase implements UseCase<void, NoParams> {
  final AuthRepository _repository;
  
  LogoutUseCase(this._repository);
  
  @override
  Future<void> call(NoParams params) async {
    await _repository.logout();
  }
}

@riverpod
LogoutUseCase logoutUseCase(LogoutUseCaseRef ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
}