import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final AppUser user = store.customer;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !embedded,
        title: const Text('حسابي'),
        actions: <Widget>[
          IconButton(
            tooltip: 'تعديل الملف',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.editProfile),
          ),
        ],
      ),
      body: StateViewWrapper(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        MockAvatar(
                          name: user.name,
                          paletteIndex: user.paletteIndex,
                          radius: 30,
                          isVerified: true,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(user.name, style: theme.textTheme.titleMedium),
                              Text(user.phone, style: theme.textTheme.bodySmall),
                              const SizedBox(height: 6),
                              StatusPill(
                                label:
                                    'عدم الحضور: ${user.noShowCount}/${AppConfig.maxNoShowsBeforeRestriction}',
                                color: user.noShowCount >= 2
                                    ? AppColors.error
                                    : AppColors.success,
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _MiniKpi(
                            'الحجوزات',
                            '${store.customerBookings.length}',
                          ),
                        ),
                        Expanded(
                          child: _MiniKpi(
                            'المحفظة',
                            AppFormatters.price(user.walletBalance),
                          ),
                        ),
                        Expanded(
                          child: _MiniKpi('النقاط', '${user.loyaltyPoints}'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _MenuGroup(
              items: <_MenuItem>[
                _MenuItem(
                  Icons.location_on_outlined,
                  'العناوين المحفوظة',
                  '${store.addresses.length} عناوين • الافتراضي: ${store.defaultAddress.label}',
                  AppRoutes.savedAddresses,
                ),
                _MenuItem(
                  Icons.photo_library_outlined,
                  'أرشيف القصات المرجعية',
                  'إعادة حجز قصاتك السابقة بضغطة واحدة',
                  AppRoutes.styleArchive,
                ),
                _MenuItem(
                  Icons.favorite_border_rounded,
                  'الصالونات المفضلة',
                  '${user.favoriteSalonIds.length} صالونات محفوظة',
                  AppRoutes.favorites,
                ),
                _MenuItem(
                  Icons.account_balance_wallet_outlined,
                  'المحفظة وطرق الدفع',
                  AppFormatters.price(user.walletBalance),
                  AppRoutes.walletPayments,
                ),
                _MenuItem(
                  Icons.loyalty_outlined,
                  'نقاط الولاء والكوبونات',
                  '${user.loyaltyPoints} نقطة • ${store.allCoupons.length} كوبونات',
                  AppRoutes.loyaltyCoupons,
                ),
                _MenuItem(
                  Icons.notifications_paused_outlined,
                  'قائمة الانتظار الذكية',
                  '${store.waitlist.length} طلبات نشطة',
                  AppRoutes.smartWaitlist,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MenuGroup(
              items: const <_MenuItem>[
                _MenuItem(
                  Icons.chat_bubble_outline_rounded,
                  'المحادثة مع الحلاق/الصالون',
                  'تواصل مباشر مع رد محاكى',
                  AppRoutes.customerChat,
                ),
                _MenuItem(
                  Icons.support_agent_rounded,
                  'الدعم الفني والشكاوى والأسئلة',
                  'الأسئلة الشائعة وتذاكر الدعم',
                  AppRoutes.supportHelp,
                ),
                _MenuItem(
                  Icons.settings_outlined,
                  'الإعدادات',
                  'الوضع الداكن، الإشعارات، اللغة',
                  AppRoutes.settings,
                ),
                _MenuItem(
                  Icons.info_outline_rounded,
                  'عن التطبيق والشروط والخصوصية',
                  'الإصدار ${AppConfig.appVersion}',
                  AppRoutes.aboutLegal,
                ),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.45)),
              ),
              onPressed: () {
                store.logoutMock();
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (_) => false,
                );
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniKpi extends StatelessWidget {
  const _MiniKpi(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
        ),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.title, this.subtitle, this.route);
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.items});
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: List<Widget>.generate(items.length, (int i) {
          final _MenuItem item = items[i];
          return Column(
            children: <Widget>[
              ListTile(
                leading: Icon(item.icon, color: AppColors.gold),
                title: Text(item.title,
                    style: Theme.of(context).textTheme.titleSmall),
                subtitle: Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).pushNamed(item.route),
              ),
              if (i < items.length - 1) const Divider(indent: 56),
            ],
          );
        }),
      ),
    );
  }
}
