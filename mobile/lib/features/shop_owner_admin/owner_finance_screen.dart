import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class OwnerFinanceScreen extends StatelessWidget {
  const OwnerFinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Barber> team = store.barbersForSalon(store.ownerSalon.id);
    const int gross = 17450;
    const int commissions = 7420;
    const int net = gross - commissions;

    return Scaffold(
      appBar: AppBar(title: const Text('التقارير المالية')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: <Widget>[
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.15,
            children: <Widget>[
              MetricStatCard(
                label: 'إجمالي المبيعات (أسبوعي)',
                value: AppFormatters.price(gross),
                icon: Icons.trending_up_rounded,
                accent: AppColors.success,
              ),
              MetricStatCard(
                label: 'صافي ربح الصالون',
                value: AppFormatters.price(net),
                icon: Icons.account_balance_wallet_outlined,
                accent: AppColors.gold,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.percent_rounded, color: AppColors.info),
              title: const Text('إجمالي عمولات الحلاقين'),
              trailing: Text(
                AppFormatters.price(commissions),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('الإيرادات حسب اليوم (ج.م)',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 12),
                  SimpleBarChart(
                    data: <BarChartDatum>[
                      BarChartDatum('سبت', 2100),
                      BarChartDatum('أحد', 1750),
                      BarChartDatum('إثنين', 1920),
                      BarChartDatum('ثلاثاء', 1680),
                      BarChartDatum('أربعاء', 2450),
                      BarChartDatum('خميس', 3400),
                      BarChartDatum('جمعة', 4150),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'توزيع العمولات حسب الحلاق'),
          const SizedBox(height: 8),
          for (int i = 0; i < team.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  title: Text(team[i].name),
                  subtitle: Text('نسبة العمولة: ${team[i].commissionPercent}%'),
                  trailing: Text(
                    AppFormatters.price(3200 - i * 750),
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
