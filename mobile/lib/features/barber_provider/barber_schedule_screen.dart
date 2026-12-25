import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class BarberScheduleScreen extends StatefulWidget {
  const BarberScheduleScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  State<BarberScheduleScreen> createState() => _BarberScheduleScreenState();
}

class _BarberScheduleScreenState extends State<BarberScheduleScreen> {
  bool _weekly = false;
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Barber barber = store.activeBarber;
    final List<Booking> all = store.bookingsForBarber(barber.id);
    final List<Booking> dayItems = _weekly
        ? all.where((Booking b) => !b.status.isTerminal).toList()
        : all
            .where((Booking b) =>
                b.startTime.year == _selectedDay.year &&
                b.startTime.month == _selectedDay.month &&
                b.startTime.day == _selectedDay.day)
            .toList();
    final List<DateTime> days = List<DateTime>.generate(
      7,
      (int i) => DateTime.now().add(Duration(days: i)),
    );

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: const Text('جدول المواعيد'),
        actions: <Widget>[
          IconButton(
            tooltip: 'تأخير +15 د',
            icon: const Icon(Icons.update_rounded),
            onPressed: () {
              final int n = store.shiftQueueDelay(barber.id);
              showAppSnackBar(
                context,
                'تم ترحيل $n حجوزات اليوم بمقدار +15 دقيقة.',
                isSuccess: true,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('عرض يومي')),
                    selected: !_weekly,
                    onSelected: (_) => setState(() => _weekly = false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('عرض أسبوعي')),
                    selected: _weekly,
                    onSelected: (_) => setState(() => _weekly = true),
                  ),
                ),
              ],
            ),
          ),
          if (!_weekly)
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: days.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, int i) {
                  final DateTime d = days[i];
                  return ChoiceChip(
                    label: Text('${AppFormatters.shortDate(d)} ${d.day}'),
                    selected: d.day == _selectedDay.day &&
                        d.month == _selectedDay.month,
                    onSelected: (_) => setState(() => _selectedDay = d),
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'فترة الراحة اليومية: 4:00 م - 4:30 م (مستبعدة تلقائياً من الحجز)',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
          Expanded(
            child: StateViewWrapper(
              isEmpty: dayItems.isEmpty,
              emptyIcon: Icons.event_available_outlined,
              emptyTitle: 'لا توجد مواعيد في هذا اليوم',
              emptySubtitle: 'جدولك متاح لاستقبال حجوزات جديدة.',
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: dayItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, int i) {
                  final Booking b = dayItems[i];
                  return BookingCard(
                    booking: b,
                    showCustomerInstead: true,
                    salonName: store.salonById(b.salonId)?.name ?? '',
                    barberName: barber.name,
                    servicesSummary: servicesSummaryFor(store, b.serviceIds),
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.barberBookingDetails,
                      arguments: b.id,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
