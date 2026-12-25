import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class AdminSubscriptionsScreen extends StatelessWidget {
  const AdminSubscriptionsScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Salon> salons = store.allSalons
        .where((Salon s) => s.approvalStatus == ApprovalStatus.approved)
        .toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !embedded,
        title: const Text('إدارة الاشتراكات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            'أي تغيير في حالة الاشتراك ينعكس فوراً على ظهور الصالون في نتائج بحث العميل.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          for (final Salon s in salons)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(s.name,
                                style: Theme.of(context).textTheme.titleSmall),
                          ),
                          StatusPill(
                            label: s.subscriptionStatus.labelAr,
                            color: s.subscriptionStatus.color,
                            compact: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(s.subscriptionPlan,
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: SubscriptionStatus.values.map((st) {
                          return ChoiceChip(
                            label: Text(st.labelAr),
                            selected: s.subscriptionStatus == st,
                            onSelected: (_) {
                              store.setSalonSubscription(s.id, st);
                              showAppSnackBar(
                                context,
                                'أصبحت حالة "${s.name}": ${st.labelAr}.',
                              );
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
