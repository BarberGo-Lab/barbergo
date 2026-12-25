import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import 'system_state_scaffold.dart';

class ForceUpdateScreen extends StatelessWidget {
  const ForceUpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SystemStateScaffold(
      icon: Icons.system_update_rounded,
      accentColor: AppColors.gold,
      title: 'يتوفر تحديث إجباري جديد',
      subtitle:
          'للاستمرار في استخدام BarberGo والاستفادة من أحدث تحسينات الأمان والحجز، يرجى تحديث التطبيق الآن.',
      extra: const Card(
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text('الإصدار الحالي'),
                  Text(AppConfig.appVersion),
                ],
              ),
              SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text('الإصدار المطلوب'),
                  Text('2.0.0', style: TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
            ],
          ),
        ),
      ),
      primaryLabel: 'تحديث التطبيق الآن',
      onPrimary: () => showAppSnackBar(
        context,
        'محاكاة: جارٍ فتح صفحة المتجر لتحميل الإصدار 2.0.0...',
        isSuccess: true,
      ),
    );
  }
}
