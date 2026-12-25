import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key, this.onSwitchTab});
  final ValueChanged<int>? onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Salon salon = store.ownerSalon;
    final List<Booking> bookings = store.bookingsForSalon(salon.id);
    final List<Barber> team = store.barbersForSalon(salon.id);
    final int pending =
        bookings.where((Booking b) => b.status == BookingStatus.pending).length;
    final int revenue = bookings
        .where((Booking b) => b.status != BookingStatus.cancelled)
        .fold<int>(0, (int a, Booking b) => a + b.totalPrice);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: onSwitchTab == null,
        title: const Text('لوحة صاحب الصالون'),
        actions: <Widget>[
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: StateViewWrapper(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            Card(
              child: ListTile(
                leading: const Icon(Icons.storefront_rounded,
                    color: AppColors.gold, size: 30),
                title: Text(salon.name,
                    style: Theme.of(context).textTheme.titleMedium),
                subtitle: Text(salon.subscriptionPlan),
                trailing: StatusPill(
                  label: salon.subscriptionStatus.labelAr,
                  color: salon.subscriptionStatus.color,
                  compact: true,
                ),
                onTap: () => Navigator.of(context)
                    .pushNamed(AppRoutes.ownerSubscription),
              ),
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.12,
              children: <Widget>[
                MetricStatCard(
                  label: 'إجمالي الإيرادات',
                  value: AppFormatters.price(revenue),
                  icon: Icons.payments_outlined,
                  accent: AppColors.success,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.ownerFinance),
                ),
                MetricStatCard(
                  label: 'إجمالي الحجوزات',
                  value: '${bookings.length}',
                  subtitle: '$pending قيد الانتظار',
                  icon: Icons.calendar_month_outlined,
                  accent: AppColors.info,
                  onTap: () => onSwitchTab != null
                      ? onSwitchTab!(1)
                      : Navigator.of(context)
                          .pushNamed(AppRoutes.ownerBookings),
                ),
                MetricStatCard(
                  label: 'فريق الحلاقين',
                  value: '${team.length}',
                  subtitle:
                      '${team.where((Barber b) => b.isAvailable).length} متاح الآن',
                  icon: Icons.groups_outlined,
                  accent: AppColors.gold,
                  onTap: () => onSwitchTab != null
                      ? onSwitchTab!(2)
                      : Navigator.of(context).pushNamed(AppRoutes.ownerTeam),
                ),
                MetricStatCard(
                  label: 'تقييم الصالون',
                  value: '${AppFormatters.rating(salon.avgRating)} ★',
                  subtitle: '${salon.reviewsCount} تقييم',
                  icon: Icons.star_rounded,
                  accent: AppColors.warning,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.ownerReviews),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('إيرادات الأسبوع (ج.م)',
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 12),
                    const SimpleBarChart(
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
            const SectionHeader(title: 'أقسام إدارة الصالون'),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: <Widget>[
                  ListTile(
                    leading: const Icon(Icons.local_offer_outlined,
                        color: AppColors.gold),
                    title: const Text('كتالوج الخدمات والعروض والكوبونات'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.ownerCatalog),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.bar_chart_rounded,
                        color: AppColors.gold),
                    title: const Text('التقارير المالية والعمولات'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.ownerFinance),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.reviews_outlined,
                        color: AppColors.gold),
                    title: const Text('متابعة التقييمات والشكاوى'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.ownerReviews),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.card_membership_outlined,
                        color: AppColors.gold),
                    title: const Text('اشتراك الصالون والباقة'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.ownerSubscription),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
