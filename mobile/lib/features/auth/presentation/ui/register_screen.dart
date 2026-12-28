
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/state/app_store_scope.dart';
import '../../../../core/widgets/app_buttons_and_inputs.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../mock/models/app_models.dart';
import '../../../../routing/app_routes.dart';












class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();

  bool _acceptedTerms = true;
  UserRole _role = UserRole.customer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final UserRole current = AppStoreScope.read(context).currentRole;

    _role = current == UserRole.superAdmin
        ? UserRole.customer
        : current;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  String get _selectedRoleKey {
    switch (_role) {
      case UserRole.customer:
        return 'CUSTOMER';
      case UserRole.barber:
        return 'BARBER';
      case UserRole.salonOwner:
        return 'SALON_OWNER';
      case UserRole.superAdmin:
        return 'CUSTOMER';
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_acceptedTerms) {
      showAppSnackBar(
        context,
        'يرجى الموافقة على الشروط والأحكام أولاً.',
        isError: true,
      );
      return;
    }

    context.read<AuthBloc>().add(
          AuthRegisterRequested(
            fullName: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            password: _passCtrl.text,
            selectedRoles: [_selectedRoleKey],
          ),
        );
  }

  void _handleAuthState(BuildContext context, AuthState state) {
    if (state.status == AuthStatus.authenticated) {
      AppStoreScope.read(context).setRole(_role);

      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.homeRouteForRole(_role),
        (_) => false,
      );
    } else if (state.status == AuthStatus.emailConfirmationRequired) {
      showAppSnackBar(
        context,
        'تم إنشاء الحساب. تحقق من بريدك الإلكتروني لتأكيد الحساب.',
      );

      Navigator.of(context).pushReplacementNamed(AppRoutes.login);
    } else if (state.status == AuthStatus.error) {
      showAppSnackBar(
        context,
        state.message ?? 'حدث خطأ أثناء إنشاء الحساب.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return BlocConsumer<AuthBloc, AuthState>(
      listener: _handleAuthState,
      builder: (context, state) {
        final bool isLoading = state.status == AuthStatus.loading;

        return Scaffold(
          appBar: AppBar(title: const Text('إنشاء حساب جديد')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'نوع الحساب',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <UserRole>[
                        UserRole.customer,
                        UserRole.barber,
                        UserRole.salonOwner,
                      ].map((UserRole role) {
                        return ChoiceChip(
                          avatar: Icon(role.icon, size: 16),
                          label: Text(role.labelAr),
                          selected: _role == role,
                          onSelected: isLoading
                              ? null
                              : (_) => setState(() => _role = role),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 18),

                    AppTextField(
                      controller: _nameCtrl,
                      label: 'الاسم الكامل',
                      hint: 'مثال: أحمد محمود حسن',
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (String? value) {
                        if (value == null || value.trim().length < 3) {
                          return 'أدخل الاسم الكامل.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 14),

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
                      hint: '6 أحرف على الأقل',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: true,
                      validator: (String? value) {
                        if (value == null || value.length < 6) {
                          return 'كلمة المرور قصيرة جداً.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    CheckboxListTile(
                      value: _acceptedTerms,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        'أوافق على شروط الاستخدام وسياسة الخصوصية وسياسة الإلغاء وعدم الحضور.',
                        style: theme.textTheme.bodySmall,
                      ),
                      onChanged: isLoading
                          ? null
                          : (bool? value) {
                              setState(() {
                                _acceptedTerms = value ?? false;
                              });
                            },
                    ),

                    const SizedBox(height: 12),

                    PrimaryButton(
                      label: isLoading
                          ? 'جارٍ إنشاء الحساب...'
                          : 'إنشاء الحساب',
                      onPressed: isLoading ? null : _submit,
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Text('لديك حساب بالفعل؟'),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => Navigator.of(context)
                                  .pushReplacementNamed(
                                    AppRoutes.login,
                                  ),
                          child: const Text('تسجيل الدخول'),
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
