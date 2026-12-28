import 'package:equatable/equatable.dart';

class AuthUserEntity extends Equatable {
  const AuthUserEntity({
    required this.id,
    required this.email,
    this.fullName,
    this.emailConfirmedAt,
  });

  final String id;
  final String email;
  final String? fullName;
  final DateTime? emailConfirmedAt;

  bool get isEmailConfirmed => emailConfirmedAt != null;

  AuthUserEntity copyWith({
    String? id,
    String? email,
    String? fullName,
    DateTime? emailConfirmedAt,
  }) {
    return AuthUserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      emailConfirmedAt: emailConfirmedAt ?? this.emailConfirmedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        fullName,
        emailConfirmedAt,
      ];
}