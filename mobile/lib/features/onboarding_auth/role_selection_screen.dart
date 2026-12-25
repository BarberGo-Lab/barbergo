import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  UserRole _selected = UserRole.customer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selected = AppStoreScope.read(context).currentRole;
  }

  String _desc(UserRole role) {
    switch (role) {
      case UserRole.customer:
        return 'استكشف أقرب الصالونات، خصّص قصتك، احجز موعدك وتابع دورك لحظياً.';
      case UserRole.barber:
        return 'أدر جدول اليوم، استعرض صور القصات المرجعية، وحدّث حالة الطابور وأرباحك.';
      case UserRole.salonOwner:
        return 'أدر الفروع وفريق الحلاقين والخدمات والعروض وتقارير الصالون المالية.';
      case UserRole.superAdmin:
        return 'معاينة لوحة اعتماد الصالونات والاشتراكات وكتالوج القصات والشكاوى.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('اختر نوع الحساب')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            const Center(child: BarberBrandLogo(size: 62)),
            const SizedBox(height: 14),
            Text(
              'كيف ستستخدم BarberGo؟',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'يمكنك التبديل بين جميع الأدوار في أي وقت من أداة معاينة الشاشات.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            for (final UserRole role in UserRole.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SelectableOptionCard(
                  title: role.labelAr,
                  subtitle: _desc(role),
                  selected: _selected == role,
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(role.icon, color: AppColors.gold),
                  ),
                  trailing:
                      role == UserRole.superAdmin ? const PhaseTwoBadge() : null,
                  onTap: () => setState(() => _selected = role),
                ),
              ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'المتابعة كـ ${_selected.labelAr}',
              onPressed: () {
                AppStoreScope.read(context).setRole(_selected);
                Navigator.of(context).pushNamed(AppRoutes.login);
              },
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: 'إنشاء حساب جديد',
              onPressed: () {
                AppStoreScope.read(context).setRole(_selected);
                Navigator.of(context).pushNamed(AppRoutes.register);
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                final store = AppStoreScope.read(context);
                store.loginMock(role: _selected);
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.homeRouteForRole(_selected),
                  (_) => false,
                );
              },
              child: const Text('دخول فوري للمعاينة دون تسجيل'),
            ),
          ],
        ),
      ),
    );
  }
}
