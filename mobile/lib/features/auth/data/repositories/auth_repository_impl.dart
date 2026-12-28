import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  Failure _mapException(Object error) {
    if (error is AuthException) {
      return AuthFailure(error.message);
    }

    if (error is NetworkException) {
      return NetworkFailure(error.message);
    }

    if (error is ServerException) {
      return ServerFailure(error.message, error.code);
    }

    return ServerFailure(error.toString());
  }

  @override
  Future<Either<Failure, AuthUserEntity>> register({
    required String fullName,
    required String email,
    required String password,
    required List<String> selectedRoles,
  }) async {
    try {
      final user = await _remoteDataSource.register(
        fullName: fullName,
        email: email,
        password: password,
        selectedRoles: selectedRoles,
      );

      return Right(user.toEntity());
    } catch (error) {
      return Left(_mapException(error));
    }
  }

  @override
  Future<Either<Failure, AuthUserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _remoteDataSource.login(
        email: email,
        password: password,
      );

      return Right(session.user.toEntity());
    } catch (error) {
      return Left(_mapException(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await _remoteDataSource.logout();
      return const Right(unit);
    } catch (error) {
      return Left(_mapException(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> sendPasswordResetEmail({
    required String email,
  }) async {
    try {
      await _remoteDataSource.sendPasswordResetEmail(email: email);
      return const Right(unit);
    } catch (error) {
      return Left(_mapException(error));
    }
  }

  @override
  Future<Either<Failure, AuthUserEntity>> updatePassword({
    required String password,
  }) async {
    try {
      final user = await _remoteDataSource.updatePassword(password: password);

      return Right(user.toEntity());
    } catch (error) {
      return Left(_mapException(error));
    }
  }

  @override
  Stream<AuthUserEntity?> get authStateChanges {
    return _remoteDataSource.authStateChanges.map((user) => user?.toEntity());
  }

  @override
  AuthUserEntity? get currentUser {
    return _remoteDataSource.currentUser?.toEntity();
  }
}
