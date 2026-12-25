import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

/// قائمة الانتظار الذكية (المرحلة الثانية من وثيقة التحليل).
class SmartWaitlistScreen extends StatelessWidget {
  const SmartWaitlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<WaitlistEntry> list = store.waitlist;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: <Widget>[
            Flexible(
              child: Text('قائمة الانتظار الذكية',
                  overflow: TextOverflow.ellipsis),
            ),
            SizedBox(width: 8),
            PhaseTwoBadge(),
          ],
        ),
      ),
      body: StateViewWrapper(
        isEmpty: list.isEmpty,
        emptyIcon: Icons.notifications_paused_outlined,
        emptyTitle: 'لست مشتركاً في أي قائمة انتظار',
        emptySubtitle:
            'عند انشغال حلاقك المفضل، انضم لقائمة الانتظار ليصلك تنبيه فوري فور إلغاء أي موعد.',
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'نراقب تلقائياً إلغاءات المواعيد لدى حلاقك المفضل ونرسل لك إشعاراً فورياً لحجز الفترة فوراً.',
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 14),
            for (final WaitlistEntry entry in list) ...<Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          MockAvatar(
                            name: store.barberById(entry.barberId)?.name ?? 'حلاق',
                            paletteIndex:
                                store.barberById(entry.barberId)?.paletteIndex ?? 0,
                            radius: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  store.barberById(entry.barberId)?.name ?? '',
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text(
                                  store.salonById(entry.salonId)?.name ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: AppColors.error),
                            onPressed: () {
                              store.leaveWaitlist(entry.id);
                              showAppSnackBar(
                                  context, 'تمت مغادرة قائمة الانتظار.');
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      StatusPill(
                        label: 'الفترة المفضلة: ${entry.preferredWindow}',
                        color: AppColors.info,
                        compact: true,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: SecondaryButton(
                              label: 'محاكاة إلغاء موعد',
                              icon: Icons.bolt_rounded,
                              onPressed: () {
                                store.simulateWaitlistAlert(entry);
                                showAppSnackBar(
                                  context,
                                  'تم إرسال إشعار: موعد اليوم 7:00 م متاح الآن!',
                                  isSuccess: true,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: PrimaryButton(
                              label: 'احجز الآن',
                              onPressed: () {
                                store.startBooking(
                                  salonId: entry.salonId,
                                  barberId: entry.barberId,
                                );
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.selectServices);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
