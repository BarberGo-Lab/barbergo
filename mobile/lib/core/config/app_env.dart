
class AppEnv {
  const AppEnv._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
  );

  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static void validate() {
    if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
      throw StateError(
        'Supabase configuration is missing. '
        'Pass SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY '
        'using --dart-define.',
      );
    }

    if (!supabaseUrl.startsWith('https://')) {
      throw StateError('SUPABASE_URL must start with https://');
    }
  }
}
