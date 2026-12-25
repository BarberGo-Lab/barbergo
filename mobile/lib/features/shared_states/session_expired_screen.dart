import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../routing/app_routes.dart';
import 'system_state_scaffold.dart';

class SessionExpiredScreen extends StatelessWidget {
  const SessionExpiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SystemStateScaffold(
      icon: Icons.lock_clock_outlined,
      accentColor: AppColors.info,
      title: 'انتهت صلاحية الجلسة',
      subtitle:
          'لأسباب أمنية، تم تسجيل خروجك تلقائياً بعد انتهاء صلاحية رمز الدخول. يرجى تسجيل الدخول مجدداً.',
      primaryLabel: 'تسجيل الدخول مرة أخرى',
      onPrimary: () {
        AppStoreScope.read(context).logoutMock();
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.login,
          (_) => false,
        );
      },
    );
  }
}
