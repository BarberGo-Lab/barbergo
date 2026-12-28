
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/state/app_store_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons_and_inputs.dart';
import '../../../../core/widgets/mock_artwork.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../mock/models/app_models.dart';
import '../../../../routing/app_routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();

  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<AuthBloc>().add(
          AuthLoginRequested(
            email: _emailCtrl.text.trim(),
            password: _passCtrl.text,
          ),
        );
  }

  void _handleAuthState(BuildContext context, AuthState state) {
    if (state.status == AuthStatus.authenticated) {
      final store = AppStoreScope.read(context);

      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.homeRouteForRole(store.currentRole),
        (_) => false,
      );
    } else if (state.status == AuthStatus.error) {
      showAppSnackBar(
        context,
        state.message ?? 'حدث خطأ أثناء تسجيل الدخول.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final ThemeData theme = Theme.of(context);

    return BlocConsumer<AuthBloc, AuthState>(
      listener: _handleAuthState,
      builder: (context, state) {
        final bool isLoading = state.status == AuthStatus.loading;

        return Scaffold(
          appBar: AppBar(title: const Text('تسجيل الدخول')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Center(
                      child: BarberBrandLogo(size: 68),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        'أهلاً بعودتك!',
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        'سجّل الدخول بحساب ${store.currentRole.labelAr} للمتابعة.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 18),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: UserRole.values
                            .where((role) => role != UserRole.superAdmin)
                            .map((UserRole role) {
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: 8,
                            ),
                            child: ChoiceChip(
                              label: Text(role.labelAr),
                              selected: store.currentRole == role,
                              onSelected: isLoading
                                  ? null
                                  : (_) => store.setRole(role),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 18),

                    AppTextField(
                      controller: _emailCtrl,
                      label: 'البريد الإلكتروني',
                      hint: 'example@email.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      validator: (String? value) {
                        final email = value?.trim() ?? '';

                        if (email.isEmpty ||
                            !RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(email)) {
                          return 'أدخل بريداً إلكترونياً صحيحاً.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 14),

                    AppTextField(
                      controller: _passCtrl,
                      label: 'كلمة المرور',
                      hint: '••••••••',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: _obscure,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() => _obscure = !_obscure);
                        },
                      ),
                      validator: (String? value) {
                        if (value == null || value.length < 6) {
                          return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل.';
                        }

                        return null;
                      },
                    ),

                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: isLoading
                            ? null
                            : () => Navigator.of(context).pushNamed(
                                  AppRoutes.forgotPassword,
                                ),
                        child: const Text('نسيت كلمة المرور؟'),
                      ),
                    ),

                    const SizedBox(height: 8),

                    PrimaryButton(
                      label: isLoading
                          ? 'جارٍ تسجيل الدخول...'
                          : 'تسجيل الدخول',
                      icon: Icons.login_rounded,
                      onPressed: isLoading ? null : _submit,
                    ),

                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'سيتم تسجيل الدخول باستخدام البريد الإلكتروني وكلمة المرور.',
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'ليس لديك حساب؟',
                          style: theme.textTheme.bodyMedium,
                        ),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => Navigator.of(context)
                                  .pushReplacementNamed(
                                    AppRoutes.register,
                                  ),
                          child: const Text('إنشاء حساب'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
