import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final user = AppStoreScope.read(context).customer;
      _nameCtrl.text = user.name;
      _phoneCtrl.text = user.phone;
      _emailCtrl.text = user.email;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('تعديل البيانات الشخصية')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Center(
            child: MockAvatar(
              name: _nameCtrl.text.isEmpty ? store.customer.name : _nameCtrl.text,
              paletteIndex: store.customer.paletteIndex,
              radius: 44,
              isVerified: true,
            ),
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: _nameCtrl,
            label: 'الاسم الكامل',
            prefixIcon: Icons.person_outline_rounded,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _phoneCtrl,
            label: 'رقم الهاتف',
            prefixIcon: Icons.phone_android_rounded,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 14),
          AppTextField(
            controller: _emailCtrl,
            label: 'البريد الإلكتروني',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 26),
          PrimaryButton(
            label: 'حفظ التعديلات',
            goldAccent: true,
            onPressed: () {
              if (_nameCtrl.text.trim().length < 3) {
                showAppSnackBar(context, 'أدخل اسماً صحيحاً.', isError: true);
                return;
              }
              store.updateCustomerProfile(
                name: _nameCtrl.text,
                phone: _phoneCtrl.text,
                email: _emailCtrl.text,
              );
              showAppSnackBar(
                context,
                'تم تحديث بياناتك الشخصية بنجاح.',
                isSuccess: true,
              );
              if (Navigator.canPop(context)) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
