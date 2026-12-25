import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

/// متتبع الطابور الحي (Uber-Style Live Queue Tracker من وثيقة التحليل).
class LiveQueueTrackerScreen extends StatelessWidget {
  const LiveQueueTrackerScreen({super.key, this.bookingId});
  final String? bookingId;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Booking booking = store.bookingById(bookingId) ??
        store.activeCustomerBooking ??
        store.customerBookings.first;
    final Barber? barber = store.barberById(booking.barberId);
    final Salon? salon = store.salonById(booking.salonId);
    final List<Booking> queue = store
        .bookingsForBarber(booking.barberId)
        .where((Booking b) => b.status.isActiveQueue)
        .toList();
    final int myIndex = queue.indexWhere((Booking b) => b.id == booking.id);
    final int ahead = myIndex < 0 ? 0 : myIndex;
    final int estWait = (ahead * 15) + booking.estimatedDelayMin;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('متتبع الطابور الحي'),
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: <Color>[AppColors.charcoal, Color(0xFF33291B)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.7),
                ),
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'بث مباشر للحالة (تحديث لحظي)',
                        style: TextStyle(
                          color: AppColors.goldLight,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    booking.status == BookingStatus.inProgress
                        ? 'دورك الآن!'
                        : '#${myIndex >= 0 ? myIndex + 1 : booking.queuePosition}',
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      color: AppColors.gold,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    booking.status == BookingStatus.inProgress
                        ? 'أنت على كرسي الحلاقة حالياً'
                        : 'ترتيبك الحالي في طابور ${barber?.name ?? ''}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _LiveMetric('قبلك في الدور', '$ahead عميل'),
                      ),
                      Expanded(
                        child: _LiveMetric(
                          'الانتظار المتوقع',
                          estWait == 0 ? 'فوراً' : '$estWait دقيقة',
                        ),
                      ),
                      Expanded(
                        child: _LiveMetric(
                          'البدء المتوقع',
                          AppFormatters.time12(booking.effectiveStartTime),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (booking.estimatedDelayMin > 0) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.update_rounded, color: AppColors.warning),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'أضاف الحلاق تأخيراً بمقدار +${booking.estimatedDelayMin} دقيقة؛ تم تحديث وقتك تلقائياً.',
                        style: const TextStyle(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: MockAvatar(
                  name: barber?.name ?? 'حلاق',
                  paletteIndex: barber?.paletteIndex ?? 0,
                  radius: 22,
                  isOnline: barber?.isAvailable,
                ),
                title: Text(barber?.name ?? ''),
                subtitle: Text(salon?.name ?? ''),
                trailing: BookingStatusBadge(status: booking.status, compact: true),
              ),
            ),
            const SizedBox(height: 18),
            SectionHeader(
              title: 'ترتيب الطابور الحالي (${queue.length})',
              subtitle: 'الأسماء الأخرى مخفية حفاظاً على الخصوصية',
            ),
            const SizedBox(height: 10),
            for (int i = 0; i < queue.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  color: queue[i].id == booking.id
                      ? AppColors.gold.withValues(alpha: 0.12)
                      : null,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: queue[i].id == booking.id
                          ? AppColors.gold
                          : theme.colorScheme.surfaceContainerHighest,
                      foregroundColor: queue[i].id == booking.id
                          ? AppColors.charcoal
                          : theme.colorScheme.onSurface,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    title: Text(
                      queue[i].id == booking.id
                          ? 'أنت (${booking.customerName})'
                          : 'عميل #${queue[i].code.substring(queue[i].code.length - 3)}',
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      'المدة: ${AppFormatters.duration(queue[i].totalDurationMin)}',
                    ),
                    trailing: BookingStatusBadge(
                      status: queue[i].status,
                      compact: true,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (booking.status == BookingStatus.confirmed)
              PrimaryButton(
                label: 'وصلت الصالون — تسجيل الوصول (Check-In)',
                icon: Icons.how_to_reg_rounded,
                goldAccent: true,
                onPressed: () {
                  store.updateBookingStatus(booking.id, BookingStatus.checkedIn);
                  showAppSnackBar(
                    context,
                    'تم تسجيل وصولك في الطابور الحي!',
                    isSuccess: true,
                  );
                },
              ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: 'تحديث بيانات الحجز',
              onPressed: () => Navigator.of(context).pushReplacementNamed(
                AppRoutes.bookingDetails,
                arguments: booking.id,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveMetric extends StatelessWidget {
  const _LiveMetric(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}
