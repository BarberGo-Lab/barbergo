
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons_and_inputs.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _sendResetEmail() {
    final email = _emailCtrl.text.trim();

    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      showAppSnackBar(
        context,
        'أدخل بريداً إلكترونياً صحيحاً.',
        isError: true,
      );
      return;
    }

    context.read<AuthBloc>().add(
          AuthPasswordResetRequested(email: email),
        );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.passwordResetEmailSent) {
          showAppSnackBar(
            context,
            'تم إرسال رابط استعادة كلمة المرور إلى بريدك الإلكتروني.',
          );
        } else if (state.status == AuthStatus.error) {
          showAppSnackBar(
            context,
            state.message ?? 'تعذر إرسال رابط استعادة كلمة المرور.',
            isError: true,
          );
        }
      },
      builder: (context, state) {
        final bool isLoading = state.status == AuthStatus.loading;

        return Scaffold(
          appBar: AppBar(
            title: const Text('نسيت كلمة المرور'),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        size: 36,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'استعادة كلمة المرور',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'أدخل بريدك الإلكتروني المسجّل وسنرسل لك رابطاً لإعادة تعيين كلمة المرور.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    controller: _emailCtrl,
                    label: 'البريد الإلكتروني',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: isLoading
                        ? 'جارٍ الإرسال...'
                        : 'إرسال رابط الاستعادة',
                    onPressed: isLoading ? null : _sendResetEmail,
                  ),
                  if (state.status ==
                      AuthStatus.passwordResetEmailSent) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'تحقق من بريدك الإلكتروني وافتح رابط الاستعادة لإكمال العملية.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
