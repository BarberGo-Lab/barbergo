import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class BarberAccountScreen extends StatelessWidget {
  const BarberAccountScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Barber barber = store.activeBarber;
    final ThemeData theme = Theme.of(context);

    final List<(IconData, String, String)> menu = <(IconData, String, String)>[
      (Icons.content_cut_rounded, 'إدارة الخدمات والأسعار', AppRoutes.barberServices),
      (Icons.access_time_rounded, 'مواعيد العمل والاستراحات', AppRoutes.barberWorkingHours),
      (Icons.photo_library_outlined, 'معرض الأعمال (Portfolio)', AppRoutes.barberPortfolio),
      (Icons.payments_outlined, 'الأرباح والتقارير والسحوبات', AppRoutes.barberEarnings),
      (Icons.star_outline_rounded, 'التقييمات الموثّقة', AppRoutes.barberReviews),
      (Icons.verified_user_outlined, 'توثيق المستندات', AppRoutes.barberVerification),
      (Icons.chat_bubble_outline_rounded, 'المحادثة مع العميل', AppRoutes.barberChat),
      (Icons.settings_outlined, 'الإعدادات', AppRoutes.settings),
      (Icons.info_outline_rounded, 'عن التطبيق والسياسات', AppRoutes.aboutLegal),
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !embedded,
        title: const Text('حساب الحلاق'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  MockAvatar(
                    name: barber.name,
                    paletteIndex: barber.paletteIndex,
                    radius: 30,
                    isVerified: barber.isVerified,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(barber.name, style: theme.textTheme.titleMedium),
                        Text(barber.specialty, style: theme.textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          children: <Widget>[
                            const StatusPill(
                              label: 'حساب موثّق',
                              color: AppColors.success,
                              compact: true,
                            ),
                            StatusPill(
                              label: 'عمولة ${barber.commissionPercent}%',
                              color: AppColors.gold,
                              compact: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: List<Widget>.generate(menu.length, (int i) {
                return Column(
                  children: <Widget>[
                    ListTile(
                      leading: Icon(menu[i].$1, color: AppColors.gold),
                      title: Text(menu[i].$2, style: theme.textTheme.titleSmall),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).pushNamed(menu[i].$3),
                    ),
                    if (i < menu.length - 1) const Divider(indent: 56),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.45)),
            ),
            onPressed: () {
              store.logoutMock();
              Navigator.of(context)
                  .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }
}
