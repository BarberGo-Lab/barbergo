import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../routing/app_routes.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _phoneCtrl =
      TextEditingController(text: '01012345678');

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('نسيت كلمة المرور')),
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
                'أدخل رقم الهاتف المسجّل وسنرسل لك رمز تحقق لإعادة تعيين كلمة المرور.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _phoneCtrl,
                label: 'رقم الهاتف',
                prefixIcon: Icons.phone_android_rounded,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'إرسال رمز التحقق',
                onPressed: () {
                  if (_phoneCtrl.text.trim().length < 10) {
                    showAppSnackBar(context, 'أدخل رقم هاتف صحيحاً.', isError: true);
                    return;
                  }
                  Navigator.of(context).pushNamed(
                    AppRoutes.otp,
                    arguments: <String, dynamic>{
                      'phone': _phoneCtrl.text,
                      'flow': 'reset',
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
