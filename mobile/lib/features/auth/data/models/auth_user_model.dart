import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/auth_user_entity.dart';

class AuthUserModel extends AuthUserEntity {
  const AuthUserModel({
    required super.id,
    required super.email,
    super.fullName,
    super.emailConfirmedAt,
  });

  factory AuthUserModel.fromSupabase(User user) {
    return AuthUserModel(
      id: user.id,
      email: user.email ?? '',
      fullName: user.userMetadata?['full_name'] as String?,
      emailConfirmedAt: user.emailConfirmedAt == null
          ? null
          : DateTime.tryParse(user.emailConfirmedAt!),
    );
  }

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      emailConfirmedAt: json['email_confirmed_at'] == null
          ? null
          : DateTime.tryParse(json['email_confirmed_at'] as String),
    );
  }

  factory AuthUserModel.fromSupabaseRow(Map<String, dynamic> row) {
    return AuthUserModel.fromJson(row);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'email_confirmed_at': emailConfirmedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toSupabase() {
    return toJson();
  }

  AuthUserEntity toEntity() {
    return AuthUserEntity(
      id: id,
      email: email,
      fullName: fullName,
      emailConfirmedAt: emailConfirmedAt,
    );
  }
@override
  AuthUserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    DateTime? emailConfirmedAt,
  }) {
    return AuthUserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      emailConfirmedAt: emailConfirmedAt ?? this.emailConfirmedAt,
    );
  }
}