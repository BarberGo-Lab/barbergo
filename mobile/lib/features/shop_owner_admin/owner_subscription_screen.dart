import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class OwnerSubscriptionScreen extends StatelessWidget {
  const OwnerSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Salon salon = store.ownerSalon;
    final bool active = salon.subscriptionStatus == SubscriptionStatus.active;

    return Scaffold(
      appBar: AppBar(title: const Text('اشتراك الصالون')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(salon.subscriptionPlan,
                            style: Theme.of(context).textTheme.titleLarge),
                      ),
                      StatusPill(
                        label: salon.subscriptionStatus.labelAr,
                        color: salon.subscriptionStatus.color,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (salon.subscriptionEndsAt != null)
                    Text(
                      'تاريخ التجديد القادم: ${AppFormatters.fullDate(salon.subscriptionEndsAt!)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 14),
                  const Text('• ظهور مميز في البحث الجغرافي والخريطة'),
                  const Text('• عدد غير محدود من الحجوزات والطابور الحي'),
                  const Text('• إدارة الفروع والحلاقين والعمولات والعروض'),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: active ? 'تجديد الاشتراك (1,200 ج.م)' : 'تفعيل الاشتراك الآن',
                    goldAccent: true,
                    onPressed: () {
                      store.setSalonSubscription(
                        salon.id,
                        SubscriptionStatus.active,
                      );
                      showAppSnackBar(
                        context,
                        'تم تفعيل اشتراك الصالون (يظهر الآن في البحث).',
                        isSuccess: true,
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  if (active)
                    SecondaryButton(
                      label: 'محاكاة انتهاء الاشتراك (لاختبار قاعدة البحث)',
                      color: AppColors.error,
                      onPressed: () {
                        store.setSalonSubscription(
                          salon.id,
                          SubscriptionStatus.expired,
                        );
                        showAppSnackBar(
                          context,
                          'تم إنهاء الاشتراك — اختفى الصالون من نتائج بحث العميل!',
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'قاعدة النظام: عند انتهاء اشتراك الصالون، يختفي فوراً من نتائج البحث الجديدة، بينما تظل الحجوزات المؤكدة مسبقاً قابلة للإتمام.',
              style: TextStyle(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
