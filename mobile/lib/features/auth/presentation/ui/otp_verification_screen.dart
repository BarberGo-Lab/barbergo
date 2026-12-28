
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons_and_inputs.dart';
import '../../../../routing/app_routes.dart';

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({
    super.key,
    this.phone = '01012345678',
    this.flow = 'login',
  });

  final String phone;
  final String flow;

  String get _title {
    switch (flow) {
      case 'register':
        return 'تأكيد البريد الإلكتروني';
      case 'reset':
        return 'استعادة كلمة المرور';
      default:
        return 'التحقق من البريد الإلكتروني';
    }
  }

  String get _description {
    switch (flow) {
      case 'register':
        return 'أرسلنا إليك رسالة تأكيد على بريدك الإلكتروني. افتح الرسالة واضغط على رابط التأكيد لتفعيل حسابك.';
      case 'reset':
        return 'افتح رسالة استعادة كلمة المرور التي أرسلناها إلى بريدك الإلكتروني واضغط على الرابط لإكمال العملية.';
      default:
        return 'يرجى التحقق من بريدك الإلكتروني واتباع الرابط الموجود في الرسالة لإكمال عملية التحقق.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mark_email_read_outlined,
                    size: 42,
                    color: AppColors.gold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                _description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.gold,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'إذا لم تجد الرسالة، تحقق من مجلد الرسائل غير المرغوب فيها (Spam).',
                        style: TextStyle(height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'العودة لتسجيل الدخول',
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.login,
                    (_) => false,
                  );
                },
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.forgotPassword,
                    (_) => false,
                  );
                },
                child: const Text('إعادة إرسال رابط الاستعادة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
