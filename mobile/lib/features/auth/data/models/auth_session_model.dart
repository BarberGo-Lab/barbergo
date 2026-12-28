import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_user_model.dart';

class AuthSessionModel {
  const AuthSessionModel({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    this.expiresAt,
  });

  final String accessToken;
  final String? refreshToken;
  final AuthUserModel user;
  final DateTime? expiresAt;

  factory AuthSessionModel.fromSupabase(Session session) {
    return AuthSessionModel(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      user: AuthUserModel.fromSupabase(session.user),
      expiresAt: session.expiresAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              session.expiresAt! * 1000,
            ),
    );
  }

  AuthSessionModel copyWith({
    String? accessToken,
    String? refreshToken,
    AuthUserModel? user,
    DateTime? expiresAt,
  }) {
    return AuthSessionModel(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      user: user ?? this.user,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}