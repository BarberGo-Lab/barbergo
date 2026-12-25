import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class BarberEarningsScreen extends StatefulWidget {
  const BarberEarningsScreen({super.key});

  @override
  State<BarberEarningsScreen> createState() => _BarberEarningsScreenState();
}

class _BarberEarningsScreenState extends State<BarberEarningsScreen> {
  String _range = 'أسبوعي';

  Future<void> _requestPayout(MockAppStore store) async {
    store.requestWithdrawal(1500, 'InstaPay — karim@instapay');
    showAppSnackBar(
      context,
      'تم إرسال طلب سحب بمبلغ 1,500 ج.م (محاكاة).',
      isSuccess: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<BarChartDatum> chart = _range == 'يومي'
        ? const <BarChartDatum>[
            BarChartDatum('10ص', 150),
            BarChartDatum('12م', 230),
            BarChartDatum('2م', 180),
            BarChartDatum('5م', 310),
            BarChartDatum('7م', 420),
          ]
        : const <BarChartDatum>[
            BarChartDatum('سبت', 620),
            BarChartDatum('أحد', 540),
            BarChartDatum('إثنين', 780),
            BarChartDatum('ثلاثاء', 0),
            BarChartDatum('أربعاء', 840),
            BarChartDatum('خميس', 1120),
            BarChartDatum('جمعة', 1350),
          ];

    return Scaffold(
      appBar: AppBar(title: const Text('الأرباح والتقارير')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[AppColors.charcoal, Color(0xFF3A2E1E)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.gold),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('الرصيد المتاح للسحب',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text(
                  AppFormatters.price(3240),
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'نسبة عمولتك الحالية: ${store.activeBarber.commissionPercent}%',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'طلب سحب 1,500 ج.م (محاكاة)',
                  goldAccent: true,
                  onPressed: () => _requestPayout(store),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: const <String>['يومي', 'أسبوعي', 'شهري'].map((String r) {
              return r;
            }).map((String r) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: ChoiceChip(
                    label: Center(child: Text(r)),
                    selected: _range == r,
                    onSelected: (_) => setState(() => _range = r),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('ملخص الأرباح ($_range)',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 14),
                  SimpleBarChart(data: chart, height: 150),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'سجل السحوبات'),
          const SizedBox(height: 8),
          for (final WithdrawalRecord w in store.withdrawals)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.account_balance_outlined,
                      color: AppColors.gold),
                  title: Text(AppFormatters.price(w.amount),
                      style: Theme.of(context).textTheme.titleSmall),
                  subtitle:
                      Text('${w.method} • ${AppFormatters.shortDate(w.date)}'),
                  trailing: StatusPill(
                    label: w.statusLabel,
                    color: w.statusLabel == 'تم التحويل'
                        ? AppColors.success
                        : AppColors.warning,
                    compact: true,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
