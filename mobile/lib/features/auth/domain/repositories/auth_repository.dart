
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthUserEntity>> register({
    required String fullName,
    required String email,
    required String password,
    required List<String> selectedRoles,
  });

  Future<Either<Failure, AuthUserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> logout();

  Future<Either<Failure, Unit>> sendPasswordResetEmail({
    required String email,
  });

  Future<Either<Failure, AuthUserEntity>> updatePassword({
    required String password,
  });

  Stream<AuthUserEntity?> get authStateChanges;

  AuthUserEntity? get currentUser;
}
