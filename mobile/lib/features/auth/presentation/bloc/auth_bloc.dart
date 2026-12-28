import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/auth_user_entity.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/observe_auth_state_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/send_password_reset_email_usecase.dart';
import '../../domain/usecases/update_password_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._registerUseCase,
    required this._loginUseCase,
    required this._logoutUseCase,
    required this._sendPasswordResetEmailUseCase,
    required this._observeAuthStateUseCase,
    required this._getCurrentUserUseCase,
    required this._updatePasswordUseCase,
  }) : super(const AuthState()) {
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthPasswordResetRequested>(_onPasswordResetRequested);
    on<AuthPasswordUpdateRequested>(_onPasswordUpdateRequested);
    on<AuthStatusSubscriptionRequested>(_onStatusSubscriptionRequested);
    on<AuthUserChanged>(_onUserChanged);
  }

  final RegisterUseCase _registerUseCase;
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final SendPasswordResetEmailUseCase _sendPasswordResetEmailUseCase;
  final ObserveAuthStateUseCase _observeAuthStateUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final UpdatePasswordUseCase _updatePasswordUseCase;

  StreamSubscription<AuthUserEntity?>? _authSubscription;

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    final result = await _registerUseCase(
      fullName: event.fullName,
      email: event.email,
      password: event.password,
      selectedRoles: event.selectedRoles,
    );

    await result.fold(
      (failure) async {
        emit(
          state.copyWith(status: AuthStatus.error, message: failure.message),
        );
      },
      (user) async {
        final currentUser = _getCurrentUserUseCase();

        if (currentUser != null) {
          emit(
            state.copyWith(
              status: AuthStatus.authenticated,
              user: currentUser,
              clearMessage: true,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: AuthStatus.emailConfirmationRequired,
              user: user,
              clearMessage: true,
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    final result = await _loginUseCase(
      email: event.email,
      password: event.password,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(status: AuthStatus.error, message: failure.message),
      ),
      (user) => emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearMessage: true,
        ),
      ),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    final result = await _logoutUseCase();

    result.fold(
      (failure) => emit(
        state.copyWith(status: AuthStatus.error, message: failure.message),
      ),
      (_) => emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
          clearMessage: true,
        ),
      ),
    );
  }

  Future<void> _onPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    final result = await _sendPasswordResetEmailUseCase(email: event.email);

    result.fold(
      (failure) => emit(
        state.copyWith(status: AuthStatus.error, message: failure.message),
      ),
      (_) => emit(
        state.copyWith(
          status: AuthStatus.passwordResetEmailSent,
          clearMessage: true,
        ),
      ),
    );
  }

  Future<void> _onPasswordUpdateRequested(
    AuthPasswordUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));

    final result = await _updatePasswordUseCase(password: event.password);

    result.fold(
      (failure) => emit(
        state.copyWith(status: AuthStatus.error, message: failure.message),
      ),
      (user) => emit(
        state.copyWith(
          status: AuthStatus.passwordUpdated,
          user: user,
          clearMessage: true,
        ),
      ),
    );
  }

  Future<void> _onStatusSubscriptionRequested(
    AuthStatusSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authSubscription?.cancel();

    _authSubscription = _observeAuthStateUseCase().listen(
      (user) => add(AuthUserChanged(user)),
      onError: (Object error) {
        add(AuthUserChanged(null));
      },
    );
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    if (event.user == null) {
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
          clearMessage: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: event.user,
          clearMessage: true,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    return super.close();
  }
}
