import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_user_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, AuthUserEntity>> call({
    required String fullName,
    required String email,
    required String password,
    required List<String> selectedRoles,
  }) {
    return _repository.register(
      fullName: fullName,
      email: email,
      password: password,
      selectedRoles: selectedRoles,
    );
  }
}