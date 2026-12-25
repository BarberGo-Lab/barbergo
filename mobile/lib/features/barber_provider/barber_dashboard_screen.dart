import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class BarberDashboardScreen extends StatelessWidget {
  const BarberDashboardScreen({super.key, this.onSwitchTab});
  final ValueChanged<int>? onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Barber barber = store.activeBarber;
    final List<Booking> myBookings = store.bookingsForBarber(barber.id);
    final int pendingCount =
        myBookings.where((Booking b) => b.status == BookingStatus.pending).length;
    final int activeQueue =
        myBookings.where((Booking b) => b.status.isActiveQueue).length;
    final List<Booking> upcoming =
        myBookings.where((Booking b) => b.status.isUpcoming).toList();
    final Booking? nextBooking = upcoming.isEmpty ? null : upcoming.first;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: onSwitchTab == null,
        title: const Text('لوحة الحلاق'),
        actions: <Widget>[
          IconButton(
            tooltip: 'مسح QR',
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.barberQrScanner),
          ),
          IconButton(
            tooltip: 'المحادثة',
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.barberChat),
          ),
        ],
      ),
      body: StateViewWrapper(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            // بطاقة الحالة (متاح / غير متاح)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: <Widget>[
                    MockAvatar(
                      name: barber.name,
                      paletteIndex: barber.paletteIndex,
                      radius: 26,
                      isOnline: barber.isAvailable,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('أهلاً، ${barber.name}',
                              style: theme.textTheme.titleMedium),
                          Text(
                            barber.isAvailable
                                ? 'أنت متاح لاستقبال الحجوزات الجديدة'
                                : 'أنت غير متاح مؤقتاً',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: barber.isAvailable
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: barber.isAvailable,
                      onChanged: (_) => store.toggleBarberAvailability(barber.id),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // زر تأخير +15 دقيقة (Dynamic Queue Shift من وثيقة التحليل)
            Card(
              color: AppColors.warning.withValues(alpha: 0.12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.update_rounded, color: AppColors.warning),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('تأخير الطابور المتسلسل',
                              style: theme.textTheme.titleSmall),
                          Text(
                            'يرحّل الأوقات المتوقعة لباقي حجوزات اليوم ويرسل إشعاراً فورياً.',
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.warning,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: () {
                        final int n = store.shiftQueueDelay(barber.id);
                        showAppSnackBar(
                          context,
                          'تم تأخير الطابور +15 دقيقة وتحديث $n حجوزات اليوم.',
                          isSuccess: true,
                        );
                      },
                      child: const Text('تأخير +15 د',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.25,
              children: <Widget>[
                MetricStatCard(
                  label: 'طلبات بانتظارك',
                  value: '$pendingCount',
                  icon: Icons.inbox_rounded,
                  accent: AppColors.warning,
                  onTap: () => onSwitchTab != null
                      ? onSwitchTab!(1)
                      : Navigator.of(context)
                          .pushNamed(AppRoutes.barberRequests),
                ),
                MetricStatCard(
                  label: 'في الطابور الآن',
                  value: '$activeQueue',
                  icon: Icons.groups_outlined,
                  accent: AppColors.info,
                  onTap: () => onSwitchTab != null
                      ? onSwitchTab!(2)
                      : Navigator.of(context)
                          .pushNamed(AppRoutes.barberSchedule),
                ),
                MetricStatCard(
                  label: 'أرباح اليوم',
                  value: AppFormatters.price(890),
                  icon: Icons.payments_outlined,
                  accent: AppColors.success,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.barberEarnings),
                ),
                MetricStatCard(
                  label: 'تقييمك الحالي',
                  value: '${AppFormatters.rating(barber.avgRating)} ★',
                  icon: Icons.star_rounded,
                  accent: AppColors.gold,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.barberReviews),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (nextBooking != null) ...<Widget>[
              const SectionHeader(title: 'الحجز الحالي / القادم'),
              const SizedBox(height: 8),
              BookingCard(
                booking: nextBooking,
                showCustomerInstead: true,
                salonName: store.salonById(nextBooking.salonId)?.name ?? '',
                barberName: barber.name,
                servicesSummary:
                    servicesSummaryFor(store, nextBooking.serviceIds),
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.barberBookingDetails,
                  arguments: nextBooking.id,
                ),
              ),
              const SizedBox(height: 18),
            ],
            const SectionHeader(title: 'إجراءات سريعة'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ActionChip(
                  avatar: const Icon(Icons.qr_code_scanner_rounded, size: 17),
                  label: const Text('مسح QR'),
                  onPressed: () => Navigator.of(context)
                      .pushNamed(AppRoutes.barberQrScanner),
                ),
                ActionChip(
                  avatar: const Icon(Icons.content_cut_rounded, size: 17),
                  label: const Text('الخدمات'),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.barberServices),
                ),
                ActionChip(
                  avatar: const Icon(Icons.access_time_rounded, size: 17),
                  label: const Text('مواعيد العمل'),
                  onPressed: () => Navigator.of(context)
                      .pushNamed(AppRoutes.barberWorkingHours),
                ),
                ActionChip(
                  avatar: const Icon(Icons.photo_library_outlined, size: 17),
                  label: const Text('معرض الأعمال'),
                  onPressed: () => Navigator.of(context)
                      .pushNamed(AppRoutes.barberPortfolio),
                ),
                ActionChip(
                  avatar: const Icon(Icons.verified_user_outlined, size: 17),
                  label: const Text('توثيق المستندات'),
                  onPressed: () => Navigator.of(context)
                      .pushNamed(AppRoutes.barberVerification),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
