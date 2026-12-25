import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../routing/app_routes.dart';
import 'system_state_scaffold.dart';

class UnauthorizedScreen extends StatelessWidget {
  const UnauthorizedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    return SystemStateScaffold(
      icon: Icons.gpp_bad_outlined,
      accentColor: AppColors.error,
      title: 'ليس لديك صلاحية الوصول',
      subtitle:
          'حسابك الحالي (${store.currentRole.labelAr}) لا يملك الصلاحية اللازمة لعرض هذه الصفحة وفق قواعد الحماية (RLS).',
      primaryLabel: 'العودة للواجهة الرئيسية',
      onPrimary: () => Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.homeRouteForRole(store.currentRole),
        (_) => false,
      ),
      secondaryLabel: 'تبديل الدور من فهرس الشاشات',
      onSecondary: () => Navigator.of(context).pushNamed(AppRoutes.uiExplorer),
    );
  }
}
