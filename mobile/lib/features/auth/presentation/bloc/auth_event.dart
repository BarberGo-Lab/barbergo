
import 'package:barbergo/features/auth/domain/entities/auth_user_entity.dart';
import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.fullName,
    required this.email,
    required this.password,
    required this.selectedRoles,
  });

  final String fullName;
  final String email;
  final String password;
  final List<String> selectedRoles;

  @override
  List<Object?> get props => [
        fullName,
        email,
        password,
        selectedRoles,
      ];
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthPasswordResetRequested extends AuthEvent {
  const AuthPasswordResetRequested({required this.email});

  final String email;

  @override
  List<Object?> get props => [email];
}

class AuthPasswordUpdateRequested extends AuthEvent {
  const AuthPasswordUpdateRequested({required this.password});

  final String password;

  @override
  List<Object?> get props => [password];
}

class AuthStatusSubscriptionRequested extends AuthEvent {
  const AuthStatusSubscriptionRequested();
}

class AuthUserChanged extends AuthEvent {
  const AuthUserChanged(this.user);

  final AuthUserEntity? user;

  @override
  List<Object?> get props => [user];
}
