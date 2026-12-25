import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import 'system_state_scaffold.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SystemStateScaffold(
      icon: Icons.build_circle_outlined,
      accentColor: AppColors.warning,
      title: 'التطبيق قيد الصيانة المؤقتة',
      subtitle:
          'نقوم حالياً بتحديث الخوادم لتحسين سرعة تتبع الطابور الحي. سنعود للعمل خلال حوالي 30 دقيقة.',
      extra: const Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text('الحجوزات المؤكدة مسبقاً محفوظة ولن تتأثر بالصيانة.'),
        ),
      ),
      primaryLabel: 'تحديث الحالة',
      onPrimary: () => showAppSnackBar(
        context,
        'لا تزال الصيانة جارية — يمكنك العودة من معاينة الشاشات.',
      ),
    );
  }
}
