import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _extraCtrl = TextEditingController();
  bool _acceptedTerms = true;
  UserRole _role = UserRole.customer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final UserRole current = AppStoreScope.read(context).currentRole;
    _role = current == UserRole.superAdmin ? UserRole.customer : current;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _extraCtrl.dispose();
    super.dispose();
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
    final store = AppStoreScope.read(context);
    store.loginMock(name: _nameCtrl.text, phone: _phoneCtrl.text, role: _role);
    Navigator.of(context).pushNamed(
      AppRoutes.otp,
      arguments: <String, dynamic>{
        'phone': _phoneCtrl.text,
        'flow': 'register',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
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
                Text('نوع الحساب', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <UserRole>[
                    UserRole.customer,
                    UserRole.barber,
                    UserRole.salonOwner,
                  ].map((UserRole r) {
                    return ChoiceChip(
                      avatar: Icon(r.icon, size: 16),
                      label: Text(r.labelAr),
                      selected: _role == r,
                      onSelected: (_) => setState(() => _role = r),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                AppTextField(
                  controller: _nameCtrl,
                  label: 'الاسم الكامل',
                  hint: 'مثال: أحمد محمود حسن',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: (String? v) =>
                      (v == null || v.trim().length < 3) ? 'أدخل الاسم الكامل.' : null,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _phoneCtrl,
                  label: 'رقم الهاتف',
                  hint: '01012345678',
                  prefixIcon: Icons.phone_android_rounded,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  validator: (String? v) => (v == null || v.trim().length < 10)
                      ? 'أدخل رقم هاتف صحيحاً.'
                      : null,
                ),
                const SizedBox(height: 14),
                if (_role == UserRole.barber) ...<Widget>[
                  AppTextField(
                    controller: _extraCtrl,
                    label: 'التخصص الرئيسي',
                    hint: 'مثال: تدريج Fade وتحديد لحية',
                    prefixIcon: Icons.content_cut_rounded,
                  ),
                  const SizedBox(height: 14),
                ] else if (_role == UserRole.salonOwner) ...<Widget>[
                  AppTextField(
                    controller: _extraCtrl,
                    label: 'اسم الصالون',
                    hint: 'مثال: جنتلمان لاونج',
                    prefixIcon: Icons.storefront_outlined,
                    validator: (String? v) => (v == null || v.trim().isEmpty)
                        ? 'أدخل اسم الصالون.'
                        : null,
                  ),
                  const SizedBox(height: 14),
                ],
                AppTextField(
                  controller: _passCtrl,
                  label: 'كلمة المرور',
                  hint: '6 أحرف على الأقل',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: true,
                  validator: (String? v) => (v == null || v.length < 6)
                      ? 'كلمة المرور قصيرة جداً.'
                      : null,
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
                  onChanged: (bool? v) =>
                      setState(() => _acceptedTerms = v ?? false),
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'إنشاء الحساب والتحقق',
                  onPressed: _submit,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Text('لديك حساب بالفعل؟'),
                    TextButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.login),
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
  }
}
