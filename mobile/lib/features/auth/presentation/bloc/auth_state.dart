
import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_user_entity.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  emailConfirmationRequired,
  passwordResetEmailSent,
  passwordUpdated,
  error,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.message,
  });

  final AuthStatus status;
  final AuthUserEntity? user;
  final String? message;

  AuthState copyWith({
    AuthStatus? status,
    AuthUserEntity? user,
    String? message,
    bool clearUser = false,
    bool clearMessage = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : user ?? this.user,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, user, message];
}
