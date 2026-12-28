
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_user_entity.dart';
import '../repositories/auth_repository.dart';

class UpdatePasswordUseCase {
  UpdatePasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, AuthUserEntity>> call({
    required String password,
  }) {
    return _repository.updatePassword(password: password);
  }
}
