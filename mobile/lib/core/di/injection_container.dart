
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source_impl.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';

import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/observe_auth_state_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/send_password_reset_email_usecase.dart';
import '../../features/auth/domain/usecases/update_password_usecase.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> setupDependencies() async {
  // EXTERNAL
  if (!sl.isRegistered<SupabaseClient>()) {
    sl.registerLazySingleton<SupabaseClient>(
      () => Supabase.instance.client,
    );
  }

  // AUTH - DATA SOURCE
  if (!sl.isRegistered<AuthRemoteDataSource>()) {
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl<SupabaseClient>()),
    );
  }

  // AUTH - REPOSITORY
  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl<AuthRemoteDataSource>()),
    );
  }

  // AUTH - USE CASES
  if (!sl.isRegistered<RegisterUseCase>()) {
    sl.registerLazySingleton<RegisterUseCase>(
      () => RegisterUseCase(sl()),
    );
  }

  if (!sl.isRegistered<LoginUseCase>()) {
    sl.registerLazySingleton<LoginUseCase>(
      () => LoginUseCase(sl()),
    );
  }

  if (!sl.isRegistered<LogoutUseCase>()) {
    sl.registerLazySingleton<LogoutUseCase>(
      () => LogoutUseCase(sl()),
    );
  }

  if (!sl.isRegistered<SendPasswordResetEmailUseCase>()) {
    sl.registerLazySingleton<SendPasswordResetEmailUseCase>(
      () => SendPasswordResetEmailUseCase(sl()),
    );
  }

  if (!sl.isRegistered<ObserveAuthStateUseCase>()) {
    sl.registerLazySingleton<ObserveAuthStateUseCase>(
      () => ObserveAuthStateUseCase(sl()),
    );
  }

  if (!sl.isRegistered<GetCurrentUserUseCase>()) {
    sl.registerLazySingleton<GetCurrentUserUseCase>(
      () => GetCurrentUserUseCase(sl()),
    );
  }

  if (!sl.isRegistered<UpdatePasswordUseCase>()) {
    sl.registerLazySingleton<UpdatePasswordUseCase>(
      () => UpdatePasswordUseCase(sl()),
    );
  }

  // AUTH - BLOC
  if (!sl.isRegistered<AuthBloc>()) {
    sl.registerFactory<AuthBloc>(
      () => AuthBloc(
        registerUseCase: sl(),
        loginUseCase: sl(),
        logoutUseCase: sl(),
        sendPasswordResetEmailUseCase: sl(),
        observeAuthStateUseCase: sl(),
        getCurrentUserUseCase: sl(),
        updatePasswordUseCase: sl(),
      ),
    );
  }

  // FUTURE FEATURES
  // CUSTOMER HOME
  // CUSTOMER BOOKING
  // BARBER PROVIDER
  // SALON PROFILE
  // LIVE QUEUE
  // SHOP OWNER ADMIN
  // CUSTOMER PROFILE
  // STYLE CATALOG
}
