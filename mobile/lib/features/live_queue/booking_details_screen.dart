import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({super.key, this.bookingId});
  final String? bookingId;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Booking booking =
        store.bookingById(bookingId) ?? store.customerBookings.first;
    final Salon? salon = store.salonById(booking.salonId);
    final Barber? barber = store.barberById(booking.barberId);
    final CatalogStyle? style = store.styleById(booking.catalogStyleId);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('حجز #${booking.code}'),
        actions: <Widget>[
          IconButton(
            tooltip: 'محادثة الحلاق',
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.customerChat),
          ),
        ],
      ),
      body: StateViewWrapper(
        skeletonKind: SkeletonKind.detail,
        child: ListView(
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
                        Expanded(
                          child: Text(
                            salon?.name ?? '',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        BookingStatusBadge(status: booking.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'الحلاق: ${barber?.name ?? ''} • ${booking.serviceType.labelAr}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${AppFormatters.fullDate(booking.startTime)} • ${AppFormatters.timeRange(booking.effectiveStartTime, booking.endTime.add(Duration(minutes: booking.estimatedDelayMin)))}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    if (booking.estimatedDelayMin > 0) ...<Widget>[
                      const SizedBox(height: 8),
                      StatusPill(
                        label:
                            'يوجد تأخير +${booking.estimatedDelayMin} دقيقة في الطابور',
                        color: AppColors.warning,
                        icon: Icons.update_rounded,
                      ),
                    ],
                    if (salon != null && !salon.isVisibleInSearch) ...<Widget>[
                      const SizedBox(height: 8),
                      const StatusPill(
                        label: 'اشتراك الصالون منتهٍ — حجزك المؤكد مستمر للإتمام',
                        color: AppColors.info,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            // شريط التقدم الحي (Stepper)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('تقدم حالة الحجز', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 14),
                    BookingProgressStepper(booking: booking),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Style Brief
            if (style != null ||
                booking.referenceImageLabel != null ||
                booking.notes != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('ملف القصة (Style Brief)',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          MockVisualBanner(
                            paletteIndex: style?.paletteIndex ?? 2,
                            icon: style?.icon ?? Icons.image_outlined,
                            width: 64,
                            height: 64,
                            iconSize: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (style != null)
                                  Text(style.title,
                                      style: theme.textTheme.titleSmall),
                                if (booking.referenceImageLabel != null)
                                  Text(
                                    '${booking.referenceImageLabel} (${booking.referenceCompressedKb ?? 300} KB)',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                if (booking.notes != null)
                                  Text(booking.notes!,
                                      style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            // التذكرة الرقمية
            if (booking.status.isUpcoming)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: <Widget>[
                      Text('التذكرة الرقمية (QR)',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 10),
                      MockQrCode(data: booking.code, size: 140),
                      const SizedBox(height: 6),
                      Text(booking.code, style: theme.textTheme.titleMedium),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            // أزرار الإجراءات
            if (booking.status == BookingStatus.confirmed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PrimaryButton(
                  label: 'تسجيل الوصول الآن (Check-In)',
                  icon: Icons.how_to_reg_rounded,
                  goldAccent: true,
                  onPressed: () {
                    store.updateBookingStatus(booking.id, BookingStatus.checkedIn);
                    showAppSnackBar(
                      context,
                      'تم تسجيل وصولك وإضافتك إلى الطابور الحي!',
                      isSuccess: true,
                    );
                  },
                ),
              ),
            if (booking.status.isActiveQueue)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PrimaryButton(
                  label: 'فتح متتبع الطابور الحي',
                  icon: Icons.track_changes_rounded,
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.liveQueue,
                    arguments: booking.id,
                  ),
                ),
              ),
            if (booking.serviceType == ServiceType.homeService &&
                booking.status == BookingStatus.onTheWay)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PrimaryButton(
                  label: 'تتبع الحلاق على الخريطة',
                  icon: Icons.two_wheeler_rounded,
                  goldAccent: true,
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.homeTracking,
                    arguments: booking.id,
                  ),
                ),
              ),
            if (booking.status == BookingStatus.pending ||
                booking.status == BookingStatus.confirmed)
              Row(
                children: <Widget>[
                  Expanded(
                    child: SecondaryButton(
                      label: 'إعادة الجدولة',
                      icon: Icons.event_repeat_rounded,
                      onPressed: () => Navigator.of(context).pushNamed(
                        AppRoutes.rescheduleBooking,
                        arguments: booking.id,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SecondaryButton(
                      label: 'إلغاء الحجز',
                      icon: Icons.cancel_outlined,
                      color: AppColors.error,
                      onPressed: () => Navigator.of(context).pushNamed(
                        AppRoutes.cancelBooking,
                        arguments: booking.id,
                      ),
                    ),
                  ),
                ],
              ),
            if (booking.status == BookingStatus.completed && !booking.isReviewed)
              PrimaryButton(
                label: 'إضافة تقييم موثق',
                icon: Icons.star_rounded,
                goldAccent: true,
                onPressed: () => Navigator.of(context).pushNamed(
                  AppRoutes.reviewBooking,
                  arguments: booking.id,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
