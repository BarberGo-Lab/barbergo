
import 'dart:async';
import 'dart:io';

import 'package:barbergo/features/auth/data/models/auth_session_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/error/exceptions.dart';
import '../models/auth_user_model.dart';
import 'auth_remote_data_source.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._client);

  final supabase.SupabaseClient _client;

  static const String _authCallbackUrl = 'barbergo://auth-callback';

  Exception _mapException(Object error) {
    if (error is AuthException) return error;
    if (error is NetworkException) return error;
    if (error is ServerException) return error;
    if (error is CacheException) return error;
    if (error is ConflictException) return error;

    if (error is SocketException || error is TimeoutException) {
      return NetworkException();
    }

    if (error is supabase.AuthException) {
      return AuthException(
        error.message,
        code: error.code,
      );
    }

    if (error is supabase.PostgrestException) {
      return ServerException(
        error.message,
        code: error.code,
      );
    }

    if (error is Exception) {
      return ServerException(error.toString());
    }

    return ServerException('Unexpected server error: $error');
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw _mapException(error);
    }
  }

  @override
  Future<AuthUserModel> register({
    required String fullName,
    required String email,
    required String password,
    required List<String> selectedRoles,
  }) {
    return _guard(() async {
      final response = await _client.auth.signUp(
        email: email.trim().toLowerCase(),
        password: password,
        emailRedirectTo: _authCallbackUrl,
        data: {
          'full_name': fullName.trim(),
          'selected_roles': selectedRoles,
        },
      );

      final user = response.user;

      if (user == null) {
        throw const AuthException(
          'We could not create your account. Please try again.',
        );
      }

      return AuthUserModel.fromSupabase(user);
    });
  }

  @override
  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final response = await _client.auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

      final session = response.session;

      if (session == null) {
        throw const AuthException(
          'Unable to create your login session.',
        );
      }

      return AuthSessionModel.fromSupabase(session);
    });
  }

  @override
  Future<void> logout() {
    return _guard(() async {
      await _client.auth.signOut();
    });
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
  }) {
    return _guard(() async {
      await _client.auth.resetPasswordForEmail(
        email.trim().toLowerCase(),
        redirectTo: _authCallbackUrl,
      );
    });
  }

  @override
  Future<AuthUserModel> updatePassword({
    required String password,
  }) {
    return _guard(() async {
      final response = await _client.auth.updateUser(
        supabase.UserAttributes(password: password),
      );

      final user = response.user;

      if (user == null) {
        throw const AuthException(
          'Unable to update your password.',
        );
      }

      return AuthUserModel.fromSupabase(user);
    });
  }

  @override
  Stream<AuthUserModel?> get authStateChanges async* {
    try {
      yield* _client.auth.onAuthStateChange.map((event) {
        final user = event.session?.user;

        return user == null
            ? null
            : AuthUserModel.fromSupabase(user);
      });
    } catch (error) {
      throw _mapException(error);
    }
  }

  @override
  AuthUserModel? get currentUser {
    try {
      final user = _client.auth.currentUser;

      return user == null
          ? null
          : AuthUserModel.fromSupabase(user);
    } catch (error) {
      throw _mapException(error);
    }
  }
}
