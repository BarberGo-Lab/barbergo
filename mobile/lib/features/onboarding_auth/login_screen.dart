import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneCtrl =
      TextEditingController(text: '01012345678');
  final TextEditingController _passCtrl =
      TextEditingController(text: '12345678');
  bool _obscure = true;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final store = AppStoreScope.read(context);
    store.loginMock(phone: _phoneCtrl.text);
    Navigator.of(context).pushNamed(
      AppRoutes.otp,
      arguments: <String, dynamic>{'phone': _phoneCtrl.text, 'flow': 'login'},
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final ThemeData theme = Theme.of(context);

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
                const Center(child: BarberBrandLogo(size: 68)),
                const SizedBox(height: 16),
                Center(
                  child: Text('أهلاً بعودتك!', style: theme.textTheme.headlineSmall),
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
                    children: UserRole.values.map((UserRole r) {
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(r.labelAr),
                          selected: store.currentRole == r,
                          onSelected: (_) => store.setRole(r),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),
                AppTextField(
                  controller: _phoneCtrl,
                  label: 'رقم الهاتف',
                  hint: '01012345678',
                  prefixIcon: Icons.phone_android_rounded,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  validator: (String? v) {
                    if (v == null || v.trim().length < 10) {
                      return 'أدخل رقم هاتف مصري صحيحاً (11 رقم).';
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
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (String? v) {
                    if (v == null || v.length < 6) {
                      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل.';
                    }
                    return null;
                  },
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () => Navigator.of(context)
                        .pushNamed(AppRoutes.forgotPassword),
                    child: const Text('نسيت كلمة المرور؟'),
                  ),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'إرسال رمز التحقق (OTP)',
                  icon: Icons.login_rounded,
                  onPressed: _submit,
                ),
                const SizedBox(height: 10),
                SecondaryButton(
                  label: 'دخول مباشر بدون OTP (للمعاينة)',
                  onPressed: () {
                    store.loginMock(phone: _phoneCtrl.text);
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.homeRouteForRole(store.currentRole),
                      (_) => false,
                    );
                  },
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
                    'للتجربة: استخدم أي رقم هاتف ثم أدخل رمز التحقق 1234.',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text('ليس لديك حساب؟', style: theme.textTheme.bodyMedium),
                    TextButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.register),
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
  }
}
