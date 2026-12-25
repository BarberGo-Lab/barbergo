import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<AppNotification> items = store.notifications;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: <Widget>[
          if (store.unreadNotificationsCount > 0)
            TextButton(
              onPressed: store.markAllNotificationsRead,
              child: const Text('قراءة الكل'),
            ),
        ],
      ),
      body: StateViewWrapper(
        isEmpty: items.isEmpty,
        emptyIcon: Icons.notifications_none_rounded,
        emptyTitle: 'لا توجد إشعارات حالياً',
        emptySubtitle: 'ستصلك هنا تنبيهات تأكيد الحجز واقتراب دورك وأي تحديثات.',
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, int i) {
            final AppNotification n = items[i];
            return Card(
              color: n.isRead
                  ? null
                  : AppColors.gold.withValues(alpha: 0.08),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  store.markNotificationRead(n.id);
                  if (n.bookingId != null) {
                    Navigator.of(context).pushNamed(
                      AppRoutes.bookingDetails,
                      arguments: n.bookingId,
                    );
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: n.accentColor.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(n.icon, size: 20, color: n.accentColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    n.title,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                if (!n.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.gold,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(n.body, style: theme.textTheme.bodySmall),
                            const SizedBox(height: 6),
                            Text(
                              AppFormatters.relativeTime(n.createdAt),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
