import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class OwnerBookingsScreen extends StatefulWidget {
  const OwnerBookingsScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  State<OwnerBookingsScreen> createState() => _OwnerBookingsScreenState();
}

class _OwnerBookingsScreenState extends State<OwnerBookingsScreen> {
  String _barberFilter = 'الكل';

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Barber> team = store.barbersForSalon(store.ownerSalon.id);
    final List<Booking> list = store.bookingsForSalon(store.ownerSalon.id).where(
      (Booking b) {
        if (_barberFilter == 'الكل') return true;
        return b.barberId == _barberFilter;
      },
    ).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: const Text('جدول حجوزات الصالون'),
      ),
      body: Column(
        children: <Widget>[
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: const Text('كل الحلاقين'),
                    selected: _barberFilter == 'الكل',
                    onSelected: (_) => setState(() => _barberFilter = 'الكل'),
                  ),
                ),
                for (final Barber b in team)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(b.name),
                      selected: _barberFilter == b.id,
                      onSelected: (_) => setState(() => _barberFilter = b.id),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StateViewWrapper(
              isEmpty: list.isEmpty,
              emptyTitle: 'لا توجد حجوزات مطابقة',
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, int i) {
                  final Booking b = list[i];
                  return BookingCard(
                    booking: b,
                    showCustomerInstead: true,
                    salonName: store.ownerSalon.name,
                    barberName: store.barberById(b.barberId)?.name ?? '',
                    servicesSummary:
                        '${store.barberById(b.barberId)?.name ?? ''} • ${servicesSummaryFor(store, b.serviceIds)}',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.barberBookingDetails,
                      arguments: b.id,
                    ),
                    footer: b.status.isTerminal
                        ? null
                        : Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: <Widget>[
                              if (b.status == BookingStatus.pending)
                                FilledButton(
                                  onPressed: () {
                                    store.updateBookingStatus(
                                        b.id, BookingStatus.confirmed);
                                    showAppSnackBar(
                                        context, 'تم تأكيد الحجز #${b.code}.',
                                        isSuccess: true);
                                  },
                                  child: const Text('تأكيد'),
                                ),
                              if (b.status == BookingStatus.confirmed)
                                FilledButton.tonal(
                                  onPressed: () => store.updateBookingStatus(
                                      b.id, BookingStatus.checkedIn),
                                  child: const Text('تسجيل وصول'),
                                ),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.error),
                                onPressed: () => store.updateBookingStatus(
                                  b.id,
                                  BookingStatus.cancelled,
                                  reason: 'إلغاء من إدارة الصالون',
                                ),
                                child: const Text('إلغاء'),
                              ),
                            ],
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
