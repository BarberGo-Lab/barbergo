import 'package:barbergo/features/auth/data/models/auth_session_model.dart';

import '../models/auth_user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthUserModel> register({
    required String fullName,
    required String email,
    required String password,
    required List<String> selectedRoles,
  });

  Future<AuthSessionModel> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<void> sendPasswordResetEmail({
    required String email,
  });

  Future<AuthUserModel> updatePassword({
    required String password,
  });

  Stream<AuthUserModel?> get authStateChanges;

  AuthUserModel? get currentUser;
}