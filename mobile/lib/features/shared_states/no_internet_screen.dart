import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';
import 'system_state_scaffold.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SystemStateScaffold(
      icon: Icons.wifi_off_rounded,
      accentColor: AppColors.error,
      title: 'انقطع الاتصال بالإنترنت',
      subtitle:
          'تحقق من اتصالك بشبكة Wi-Fi أو بيانات الهاتف ثم أعد المحاولة لمتابعة تصفح الصالونات والطابور الحي.',
      primaryLabel: 'إعادة المحاولة',
      onPrimary: () {
        final store = AppStoreScope.read(context);
        store.setPreviewState(UiPreviewState.normal);
        showAppSnackBar(context, 'تمت استعادة الاتصال (محاكاة).', isSuccess: true);
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        } else {
          Navigator.of(context)
              .pushReplacementNamed(AppRoutes.homeRouteForRole(store.currentRole));
        }
      },
    );
  }
}
