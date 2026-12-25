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

/// تفاصيل الحجز النشط للحلاق مع معاينة Style Brief وأزرار تغيير الحالة + No-Show + QR.
class BarberActiveBookingScreen extends StatelessWidget {
  const BarberActiveBookingScreen({super.key, this.bookingId});
  final String? bookingId;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Booking booking = store.bookingById(bookingId) ??
        store.bookingsForBarber(store.activeBarber.id).first;
    final CatalogStyle? style = store.styleById(booking.catalogStyleId);
    final ThemeData theme = Theme.of(context);

    void setStatus(BookingStatus st, String msg) {
      store.updateBookingStatus(booking.id, st);
      showAppSnackBar(context, msg, isSuccess: true);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('حجز #${booking.code}'),
        actions: <Widget>[
          IconButton(
            tooltip: 'مسح QR',
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.barberQrScanner),
          ),
          IconButton(
            tooltip: 'محادثة العميل',
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.barberChat),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      MockAvatar(
                        name: booking.customerName,
                        paletteIndex: 2,
                        radius: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(booking.customerName,
                                style: theme.textTheme.titleMedium),
                            Text(booking.customerPhone,
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      BookingStatusBadge(status: booking.status),
                    ],
                  ),
                  const Divider(height: 22),
                  Text(
                    'الخدمات: ${servicesSummaryFor(store, booking.serviceIds)}',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الموعد: ${AppFormatters.shortDate(booking.startTime)} • ${AppFormatters.time12(booking.effectiveStartTime)} (${AppFormatters.duration(booking.totalDurationMin)})',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    'المكان: ${booking.serviceType.labelAr} • الإجمالي: ${AppFormatters.price(booking.totalPrice)}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (booking.homeAddress != null)
                    Text('العنوان: ${booking.homeAddress}',
                        style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // معاينة ملف القصة (Style Brief) والصورة المرجعية قبل وصول العميل
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionHeader(
                    title: 'ملف القصة والصورة المرجعية',
                    subtitle: 'مواصفات العميل المطلوبة قبل البدء',
                  ),
                  const SizedBox(height: 10),
                  if (style != null || booking.referenceImageLabel != null)
                    MockVisualBanner(
                      paletteIndex: style?.paletteIndex ?? 3,
                      icon: style?.icon ?? Icons.image_rounded,
                      height: 148,
                      iconSize: 40,
                      bottomWidget: Text(
                        style?.title ?? booking.referenceImageLabel ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else
                    Text('لم يرفق العميل صورة مرجعية.',
                        style: theme.textTheme.bodySmall),
                  if (booking.notes != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'ملاحظة العميل: "${booking.notes}"',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: BookingProgressStepper(booking: booking),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'تحديث حالة الحجز (ينعكس فوراً للعميل)'),
          const SizedBox(height: 10),
          if (booking.status == BookingStatus.pending)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PrimaryButton(
                label: 'قبول وتأكيد الحجز',
                goldAccent: true,
                onPressed: () =>
                    setStatus(BookingStatus.confirmed, 'تم تأكيد الحجز.'),
              ),
            ),
          if (booking.status == BookingStatus.confirmed &&
              booking.serviceType == ServiceType.homeService)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PrimaryButton(
                label: 'في الطريق إلى العميل',
                icon: Icons.two_wheeler_rounded,
                goldAccent: true,
                onPressed: () =>
                    setStatus(BookingStatus.onTheWay, 'الحالة: في الطريق.'),
              ),
            ),
          if (booking.status == BookingStatus.confirmed ||
              booking.status == BookingStatus.onTheWay)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PrimaryButton(
                label: booking.serviceType == ServiceType.homeService
                    ? 'وصلت إلى موقع العميل'
                    : 'تسجيل وصول العميل (Check-In)',
                icon: Icons.how_to_reg_rounded,
                goldAccent: true,
                onPressed: () =>
                    setStatus(BookingStatus.checkedIn, 'تم تسجيل الوصول.'),
              ),
            ),
          if (booking.status == BookingStatus.checkedIn)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PrimaryButton(
                label: 'بدء الخدمة الآن',
                icon: Icons.content_cut_rounded,
                goldAccent: true,
                onPressed: () =>
                    setStatus(BookingStatus.inProgress, 'بدأت الخدمة الآن!'),
              ),
            ),
          if (booking.status == BookingStatus.inProgress)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PrimaryButton(
                label: 'إنهاء الخدمة (مكتمل)',
                icon: Icons.task_alt_rounded,
                goldAccent: true,
                onPressed: () => setStatus(
                  BookingStatus.completed,
                  'تم إنهاء الحجز وفتح التقييم للعميل!',
                ),
              ),
            ),
          if (!booking.status.isTerminal)
            Row(
              children: <Widget>[
                Expanded(
                  child: SecondaryButton(
                    label: 'تأخير +15 د',
                    icon: Icons.update_rounded,
                    color: AppColors.warning,
                    onPressed: () {
                      store.shiftQueueDelay(booking.barberId);
                      showAppSnackBar(
                        context,
                        'تم إرسال تنبيه تأخير +15 دقيقة.',
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SecondaryButton(
                    label: 'لم يحضر (No-Show)',
                    icon: Icons.person_off_outlined,
                    color: AppColors.error,
                    onPressed: () => setStatus(
                      BookingStatus.noShow,
                      'تم تسجيل عدم حضور العميل وتحرير الفترة.',
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
