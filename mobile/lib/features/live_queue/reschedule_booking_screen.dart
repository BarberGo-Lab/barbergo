import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class RescheduleBookingScreen extends StatefulWidget {
  const RescheduleBookingScreen({super.key, this.bookingId});
  final String? bookingId;

  @override
  State<RescheduleBookingScreen> createState() =>
      _RescheduleBookingScreenState();
}

class _RescheduleBookingScreenState extends State<RescheduleBookingScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  DateTime? _pickedSlot;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Booking booking = store.bookingById(widget.bookingId) ??
        store.activeCustomerBooking ??
        store.customerBookings.first;
    final List<DateTime> days = List<DateTime>.generate(
      7,
      (int i) => DateTime.now().add(Duration(days: i)),
    );
    final List<TimeSlotInfo> slots = store.generateSlots(
      date: _selectedDate,
      requiredDurationMin: booking.totalDurationMin,
      barberId: booking.barberId,
      excludeBookingId: booking.id,
    );
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('إعادة جدولة الحجز')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.event_repeat_rounded,
                    color: AppColors.gold),
                title: Text('حجز #${booking.code}'),
                subtitle: Text(
                  'الموعد الحالي: ${AppFormatters.shortDate(booking.startTime)} • ${AppFormatters.time12(booking.startTime)} (${AppFormatters.duration(booking.totalDurationMin)})',
                ),
              ),
            ),
          ),
          SizedBox(
            height: 70,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, int i) {
                final DateTime d = days[i];
                final bool active = d.day == _selectedDate.day &&
                    d.month == _selectedDate.month;
                return ChoiceChip(
                  label: Text('${AppFormatters.weekdayShort(d)} ${d.day}'),
                  selected: active,
                  onSelected: (_) => setState(() {
                    _selectedDate = d;
                    _pickedSlot = null;
                  }),
                );
              },
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: slots.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.0,
              ),
              itemBuilder: (_, int i) {
                final TimeSlotInfo s = slots[i];
                final bool selected = _pickedSlot != null &&
                    _pickedSlot!.isAtSameMomentAs(s.startTime);
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: s.status.isSelectable
                      ? () => setState(() => _pickedSlot = s.startTime)
                      : () => showAppSnackBar(
                            context,
                            s.reason ?? s.status.labelAr,
                            isError: true,
                          ),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.gold.withValues(alpha: 0.22)
                          : (s.status.isSelectable
                              ? theme.colorScheme.surface
                              : theme.colorScheme.surfaceContainer),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? AppColors.gold
                            : theme.colorScheme.outline,
                        width: selected ? 1.8 : 1,
                      ),
                    ),
                    child: Text(
                      AppFormatters.time12(s.startTime),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: s.status.isSelectable
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PrimaryButton(
            label: 'تأكيد الموعد الجديد',
            goldAccent: true,
            onPressed: _pickedSlot == null
                ? null
                : () {
                    store.rescheduleBooking(booking.id, _pickedSlot!);
                    showAppSnackBar(
                      context,
                      'تمت إعادة جدولة الحجز بنجاح!',
                      isSuccess: true,
                    );
                    if (Navigator.canPop(context)) Navigator.pop(context);
                  },
          ),
        ),
      ),
    );
  }
}
