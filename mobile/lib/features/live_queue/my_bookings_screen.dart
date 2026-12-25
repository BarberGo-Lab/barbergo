import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Booking> all = store.customerBookings;
    final List<Booking> upcoming =
        all.where((Booking b) => b.status.isUpcoming).toList();
    final List<Booking> completed =
        all.where((Booking b) => b.status == BookingStatus.completed).toList();
    final List<Booking> cancelled = all
        .where((Booking b) =>
            b.status == BookingStatus.cancelled || b.status == BookingStatus.noShow)
        .toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !embedded,
          title: const Text('حجوزاتي'),
          bottom: TabBar(
            tabs: <Tab>[
              Tab(text: 'القادمة (${upcoming.length})'),
              Tab(text: 'المكتملة (${completed.length})'),
              Tab(text: 'الملغاة (${cancelled.length})'),
            ],
          ),
        ),
        body: StateViewWrapper(
          child: TabBarView(
            children: <Widget>[
              _BookingList(
                items: upcoming,
                emptyTitle: 'لا توجد حجوزات قادمة',
                emptySubtitle: 'احجز موعدك القادم الآن وتابع دورك لحظياً.',
                store: store,
              ),
              _BookingList(
                items: completed,
                emptyTitle: 'لا توجد حجوزات مكتملة بعد',
                emptySubtitle: 'ستظهر زياراتك السابقة هنا مع خيار إعادة الحجز والتقييم.',
                store: store,
              ),
              _BookingList(
                items: cancelled,
                emptyTitle: 'لا توجد حجوزات ملغاة',
                emptySubtitle: 'رائع! لم تقم بإلغاء أي حجز.',
                store: store,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.items,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.store,
  });

  final List<Booking> items;
  final String emptyTitle;
  final String emptySubtitle;
  final MockAppStore store;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.calendar_today_outlined,
        title: emptyTitle,
        subtitle: emptySubtitle,
        actionLabel: 'استكشاف الصالونات',
        onAction: () => Navigator.of(context).pushNamed(AppRoutes.searchSalons),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, int i) {
        final Booking b = items[i];
        return BookingCard(
          booking: b,
          salonName: store.salonById(b.salonId)?.name ?? 'صالون',
          barberName: store.barberById(b.barberId)?.name ?? 'حلاق',
          servicesSummary: servicesSummaryFor(store, b.serviceIds),
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.bookingDetails,
            arguments: b.id,
          ),
          footer: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              if (b.status == BookingStatus.checkedIn ||
                  b.status == BookingStatus.inProgress ||
                  b.status == BookingStatus.confirmed)
                FilledButton.tonal(
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.liveQueue,
                    arguments: b.id,
                  ),
                  child: const Text('تتبع الطابور'),
                ),
              if (b.serviceType == ServiceType.homeService &&
                  b.status == BookingStatus.onTheWay)
                FilledButton.tonal(
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.homeTracking,
                    arguments: b.id,
                  ),
                  child: const Text('تتبع الحلاق'),
                ),
              if (b.status == BookingStatus.completed && !b.isReviewed)
                FilledButton(
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.reviewBooking,
                    arguments: b.id,
                  ),
                  child: const Text('قيّم الزيارة'),
                ),
              if (b.status == BookingStatus.completed)
                OutlinedButton.icon(
                  onPressed: () {
                    store.rebookFromBooking(b);
                    Navigator.of(context).pushNamed(AppRoutes.selectDateTime);
                  },
                  icon: const Icon(Icons.replay_rounded, size: 16),
                  label: const Text('احجز نفس القصة'),
                ),
            ],
          ),
        );
      },
    );
  }
}
