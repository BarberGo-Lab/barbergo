
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/config/app_env.dart';
import 'core/di/injection_container.dart';
import 'core/state/app_store_scope.dart';
import 'core/theme/app_theme.dart';
import 'dev_preview/ui_explorer_overlay.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'mock/mock_app_store.dart';
import 'routing/app_router.dart';
import 'routing/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppEnv.validate();

  await Supabase.initialize(
    url: AppEnv.supabaseUrl,
    publishableKey: AppEnv.supabasePublishableKey,
  );

  await setupDependencies();

  runApp(const BarberGoApp());
}

class BarberGoApp extends StatefulWidget {
  const BarberGoApp({
    super.key,
    this.initialRoute = AppRoutes.splash,
  });

  final String initialRoute;

  @override
  State<BarberGoApp> createState() => _BarberGoAppState();
}

class _BarberGoAppState extends State<BarberGoApp> {
  final MockAppStore _store = MockAppStore();

  final GlobalKey<NavigatorState> _navigatorKey =
      GlobalKey<NavigatorState>();

  final ValueNotifier<bool> _isOnExplorer =
      ValueNotifier<bool>(false);

  late final UiExplorerRouteObserver _routeObserver =
      UiExplorerRouteObserver(_isOnExplorer);

  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();

    _listenToAuthEvents();
  }

  void _listenToAuthEvents() {
    _authSubscription =
        Supabase.instance.client.auth.onAuthStateChange.listen(
      (authState) {
        if (authState.event == AuthChangeEvent.passwordRecovery) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;

            _navigatorKey.currentState?.pushNamedAndRemoveUntil(
              AppRoutes.resetPassword,
              (_) => false,
            );
          });
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Auth deep link error: $error');
      },
    );
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _store.dispose();
    _isOnExplorer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>(
      create: (_) => sl<AuthBloc>()
        ..add(const AuthStatusSubscriptionRequested()),
      child: AppStoreScope(
        store: _store,
        child: ListenableBuilder(
          listenable: _store,
          builder: (BuildContext context, _) {
            return MaterialApp(
              title: AppConfig.appName,
              debugShowCheckedModeBanner: false,
              navigatorKey: _navigatorKey,
              navigatorObservers: <NavigatorObserver>[
                _routeObserver,
              ],
              locale: const Locale('ar', 'EG'),
              supportedLocales: const <Locale>[
                Locale('ar', 'EG'),
                Locale('ar'),
              ],
              localizationsDelegates:
                  GlobalMaterialLocalizations.delegates,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: _store.themeMode,
              initialRoute: widget.initialRoute,
              onGenerateInitialRoutes: (String initialRoute) =>
                  <Route<dynamic>>[
                AppRouter.onGenerateRoute(
                  RouteSettings(name: initialRoute),
                ),
              ],
              onGenerateRoute: AppRouter.onGenerateRoute,
              builder: (BuildContext context, Widget? child) {
                return Directionality(
                  textDirection: TextDirection.rtl,
                  child: kEnableUiExplorer
                      ? UiExplorerOverlay(
                          navigatorKey: _navigatorKey,
                          isOnExplorer: _isOnExplorer,
                          child: child ?? const SizedBox.shrink(),
                        )
                      : (child ?? const SizedBox.shrink()),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
