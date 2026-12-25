import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key, this.bookingId});
  final String? bookingId;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Booking booking = store.bookingById(bookingId) ??
        store.bookingById(store.lastCreatedBookingId) ??
        store.customerBookings.first;
    final Salon? salon = store.salonById(booking.salonId);
    final Barber? barber = store.barberById(booking.barberId);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('تأكيد الحجز والتذكرة')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: <Widget>[
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 46,
                  color: AppColors.success,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'تم إرسال طلب الحجز بنجاح!',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'ظهر الحجز الآن في تبويب "القادمة" وفي قائمة الطلبات الواردة لدى الحلاق.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          '#${booking.code}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        BookingStatusBadge(status: booking.status),
                      ],
                    ),
                    const SizedBox(height: 16),
                    MockQrCode(data: booking.code, size: 170),
                    const SizedBox(height: 8),
                    Text(
                      'اعرض هذا الرمز عند الوصول لتسجيل دخولك في الطابور',
                      style: theme.textTheme.labelSmall,
                    ),
                    const Divider(height: 26),
                    _TicketLine('الصالون', salon?.name ?? ''),
                    _TicketLine('الحلاق', barber?.name ?? ''),
                    _TicketLine(
                      'الخدمات',
                      servicesSummaryFor(store, booking.serviceIds),
                    ),
                    _TicketLine(
                      'الموعد',
                      '${AppFormatters.shortDate(booking.startTime)} • ${AppFormatters.time12(booking.startTime)}',
                    ),
                    _TicketLine('وسيلة الدفع', booking.paymentMethod.labelAr),
                    _TicketLine(
                      'الإجمالي',
                      AppFormatters.price(booking.totalPrice),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'متابعة الطابور الحي',
              icon: Icons.track_changes_rounded,
              goldAccent: true,
              onPressed: () => Navigator.of(context).pushReplacementNamed(
                AppRoutes.liveQueue,
                arguments: booking.id,
              ),
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: 'عرض حجوزاتي',
              onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.customerShell,
                (_) => false,
                arguments: 2,
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.customerShell,
                (_) => false,
              ),
              child: const Text('العودة إلى الرئيسية'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketLine extends StatelessWidget {
  const _TicketLine(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 90,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.titleSmall),
          ),
        ],
      ),
    );
  }
}
