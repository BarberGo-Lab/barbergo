import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../routing/app_routes.dart';
import 'system_state_scaffold.dart';

/// حالة حدية من التحليل: تكرار No-Show 3 مرات يقيّد الحجز الفوري للعميل.
class NoShowRestrictedScreen extends StatelessWidget {
  const NoShowRestrictedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    return SystemStateScaffold(
      icon: Icons.person_off_outlined,
      accentColor: AppColors.error,
      title: 'تم تقييد الحجز الفوري مؤقتاً',
      subtitle:
          'وصلت إلى ${store.customer.noShowCount} من ${AppConfig.maxNoShowsBeforeRestriction} حالات عدم حضور (No-Show). للحفاظ على وقت الصالونات، تواصل مع الدعم أو ادفع عربوناً لتفعيل الحجز.',
      extra: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
              const SizedBox(width: 8),
              Text(
                'سجل عدم الحضور: ${store.customer.noShowCount} / ${AppConfig.maxNoShowsBeforeRestriction}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
      primaryLabel: 'التواصل مع الدعم الفني',
      onPrimary: () => Navigator.of(context).pushNamed(AppRoutes.supportHelp),
      secondaryLabel: 'فك القيد وتصفير العداد (للمعاينة)',
      onSecondary: () {
        store.setCustomerNoShowCount(0);
        showAppSnackBar(
          context,
          'تم تصفير عداد عدم الحضور للمعاينة.',
          isSuccess: true,
        );
        if (Navigator.canPop(context)) Navigator.pop(context);
      },
    );
  }
}
