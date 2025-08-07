import 'package:monitor/core/use_case/usecase.dart';
import 'package:monitor/features/auth/auth_repository.dart';

import 'package:monitor/features/auth/repositories/auth_repository_impl.dart';
import 'package:monitor/features/auth/user.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'get_current_user_usecase.g.dart';

class GetCurrentUserUseCase implements UseCase<User?, NoParams> {
  final AuthRepository _repository;
  
  GetCurrentUserUseCase(this._repository);
  
  @override
  Future<User?> call(NoParams params) async {
    return await _repository.getCurrentUser();
  }
}

@riverpod
GetCurrentUserUseCase getCurrentUserUseCase(GetCurrentUserUseCaseRef ref) {
  return GetCurrentUserUseCase(ref.watch(authRepositoryProvider));
}