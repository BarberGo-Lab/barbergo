import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  String _district = 'مدينة نصر';
  final Set<String> _prefs = <String>{'فيد', 'لحية'};

  static const List<String> _districts = <String>[
    'مدينة نصر',
    'مصر الجديدة',
    'المعادي',
    'التجمع الخامس',
    'المهندسين',
    'الزمالك',
  ];

  static const List<String> _interests = <String>[
    'فيد',
    'كلاسيك',
    'لحية',
    'كيرلي',
    'عناية بالبشرة',
    'باقة عريس',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final customer = AppStoreScope.read(context).customer;
    if (_nameCtrl.text.isEmpty) _nameCtrl.text = customer.name;
    if (_emailCtrl.text.isEmpty) _emailCtrl.text = customer.email;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('استكمال الملف الشخصي')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Center(
              child: MockAvatar(
                name: _nameCtrl.text.isEmpty ? store.customer.name : _nameCtrl.text,
                paletteIndex: 0,
                radius: 42,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: () => showAppSnackBar(
                  context,
                  'تم اختيار صورة رمزية محاكاة للملف الشخصي.',
                ),
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: const Text('تغيير الصورة (محاكاة)'),
              ),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _nameCtrl,
              label: 'الاسم الكامل',
              prefixIcon: Icons.person_outline_rounded,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _emailCtrl,
              label: 'البريد الإلكتروني',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _district,
              decoration: const InputDecoration(
                labelText: 'الحي / المنطقة',
                prefixIcon: Icon(Icons.location_city_outlined),
              ),
              items: _districts
                  .map((String d) => DropdownMenuItem<String>(value: d, child: Text(d)))
                  .toList(),
              onChanged: (String? v) {
                if (v != null) setState(() => _district = v);
              },
            ),
            const SizedBox(height: 18),
            Text('القصات والخدمات المفضلة', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _interests.map((String tag) {
                final bool selected = _prefs.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: selected,
                  onSelected: (bool v) {
                    setState(() {
                      if (v) {
                        _prefs.add(tag);
                      } else {
                        _prefs.remove(tag);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'حفظ والمتابعة',
              onPressed: () {
                store.updateCustomerProfile(
                  name: _nameCtrl.text,
                  phone: store.customer.phone,
                  email: _emailCtrl.text,
                );
                if (store.currentRole == UserRole.customer) {
                  Navigator.of(context)
                      .pushReplacementNamed(AppRoutes.locationPermission);
                } else {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.homeRouteForRole(store.currentRole),
                    (_) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
