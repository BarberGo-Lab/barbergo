import 'dart:async';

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

class BarberRequestsScreen extends StatefulWidget {
  const BarberRequestsScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  State<BarberRequestsScreen> createState() => _BarberRequestsScreenState();
}

class _BarberRequestsScreenState extends State<BarberRequestsScreen> {
  Timer? _timer;
  int _tick = 240;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _tick = _tick > 0 ? _tick - 1 : 240);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Booking> pending = store
        .bookingsForBarber(store.activeBarber.id)
        .where((Booking b) => b.status == BookingStatus.pending)
        .toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: Text('الطلبات الواردة (${pending.length})'),
      ),
      body: StateViewWrapper(
        isEmpty: pending.isEmpty,
        emptyIcon: Icons.mark_email_read_outlined,
        emptyTitle: 'لا توجد طلبات واردة حالياً',
        emptySubtitle:
            'أي حجز جديد ينشئه العميل سيظهر هنا فوراً مع مؤقت القبول أو الرفض.',
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: pending.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, int i) {
            final Booking b = pending[i];
            final int rem = (_tick + i * 95) % 600;
            return BookingCard(
              booking: b,
              showCustomerInstead: true,
              salonName: store.salonById(b.salonId)?.name ?? '',
              barberName: store.activeBarber.name,
              servicesSummary: servicesSummaryFor(store, b.serviceIds),
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.barberBookingDetails,
                arguments: b.id,
              ),
              footer: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.timer_outlined,
                          size: 15, color: AppColors.warning),
                      const SizedBox(width: 4),
                      Text(
                        'يرجى الرد خلال ${AppFormatters.countdown(rem)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: PrimaryButton(
                          label: 'قبول',
                          goldAccent: true,
                          icon: Icons.check_rounded,
                          onPressed: () {
                            store.updateBookingStatus(
                                b.id, BookingStatus.confirmed);
                            showAppSnackBar(
                              context,
                              'تم قبول الحجز #${b.code} (انعكس فوراً لدى العميل).',
                              isSuccess: true,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SecondaryButton(
                          label: 'رفض',
                          color: AppColors.error,
                          icon: Icons.close_rounded,
                          onPressed: () {
                            store.updateBookingStatus(
                              b.id,
                              BookingStatus.cancelled,
                              reason: 'مرفوض من الحلاق لعدم التفرغ',
                            );
                            showAppSnackBar(
                              context,
                              'تم رفض الطلب #${b.code} وتحرير الفترة.',
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
