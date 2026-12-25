import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

/// تتبع الحلاق المنزلي لحظياً على الخريطة (المرحلة الثانية).
class HomeServiceTrackingScreen extends StatefulWidget {
  const HomeServiceTrackingScreen({super.key, this.bookingId});
  final String? bookingId;

  @override
  State<HomeServiceTrackingScreen> createState() =>
      _HomeServiceTrackingScreenState();
}

class _HomeServiceTrackingScreenState extends State<HomeServiceTrackingScreen> {
  double _progress = 0.35; // 0 = الصالون، 1 = وصل للمنزل

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Booking booking = store.bookingById(widget.bookingId) ??
        store.customerBookings.firstWhere(
          (Booking b) => b.serviceType == ServiceType.homeService,
          orElse: () => store.customerBookings.first,
        );
    final Barber? barber = store.barberById(booking.barberId);
    const Offset start = Offset(0.32, 0.72);
    const Offset end = Offset(0.68, 0.42);
    final Offset current = Offset.lerp(start, end, _progress)!;
    final int etaMin = ((1 - _progress) * 18).round();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: <Widget>[
            Flexible(
              child: Text('تتبع الحلاق المنزلي', overflow: TextOverflow.ellipsis),
            ),
            SizedBox(width: 8),
            PhaseTwoBadge(),
          ],
        ),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: MockCairoMap(
              height: double.infinity,
              userPosition: end,
              barberPosition: current,
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border(
                  top: BorderSide(color: Theme.of(context).colorScheme.outline),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          etaMin == 0
                              ? 'وصل الحلاق إلى موقعك!'
                              : 'الوصول المتوقع خلال $etaMin دقيقة',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      BookingStatusBadge(status: booking.status, compact: true),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    booking.homeAddress ?? store.defaultAddress.formattedAddress,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 7,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppColors.gold),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      MockAvatar(
                        name: barber?.name ?? 'حلاق',
                        paletteIndex: barber?.paletteIndex ?? 0,
                        radius: 22,
                        isOnline: true,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(barber?.name ?? '',
                                style: Theme.of(context).textTheme.titleSmall),
                            Text(
                              barber?.specialty ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.customerChat),
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: _progress >= 1
                        ? 'إعادة محاكاة الرحلة'
                        : 'تحريك الحلاق خطوة للأمام (محاكاة)',
                    icon: Icons.two_wheeler_rounded,
                    onPressed: () {
                      setState(() {
                        _progress = _progress >= 1
                            ? 0.2
                            : (_progress + 0.35).clamp(0.0, 1.0);
                      });
                      if (_progress >= 1) {
                        store.updateBookingStatus(
                          booking.id,
                          BookingStatus.checkedIn,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
