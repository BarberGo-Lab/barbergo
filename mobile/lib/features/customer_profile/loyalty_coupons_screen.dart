import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class LoyaltyCouponsScreen extends StatelessWidget {
  const LoyaltyCouponsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final int points = store.customer.loyaltyPoints;
    final double progress = (points / 1000).clamp(0.0, 1.0);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('نقاط الولاء والكوبونات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[AppColors.charcoal, Color(0xFF47351B)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.gold),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Row(
                  children: <Widget>[
                    Icon(Icons.workspace_premium_rounded, color: AppColors.gold),
                    SizedBox(width: 8),
                    Text(
                      'الفئة الذهبية (Gold Member)',
                      style: TextStyle(
                        color: AppColors.goldLight,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '$points نقطة',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: Colors.white24,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.gold),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'متبقي ${(1000 - points).clamp(0, 1000)} نقطة للوصول إلى فئة VIP (+40 نقطة لكل حجز مكتمل).',
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.redeem_rounded, color: AppColors.gold),
              title: const Text('استبدال 250 نقطة بكوبون 50 ج.م'),
              subtitle: const Text('يضاف فوراً لقائمة الكوبونات أدناه'),
              trailing: FilledButton(
                onPressed: points < 250
                    ? null
                    : () {
                        final String code =
                            'GOLD${DateTime.now().millisecond}';
                        final String? err =
                            store.redeemLoyaltyPoints(250, code, 50);
                        if (err != null) {
                          showAppSnackBar(context, err, isError: true);
                        } else {
                          showAppSnackBar(
                            context,
                            'مبروك! حصلت على الكوبون $code.',
                            isSuccess: true,
                          );
                        }
                      },
                child: const Text('استبدال'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'الكوبونات المتاحة'),
          const SizedBox(height: 10),
          for (final Coupon c in store.allCoupons)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              c.code,
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(c.title, style: theme.textTheme.titleSmall),
                            Text(c.description, style: theme.textTheme.bodySmall),
                            Text('ينتهي: ${c.expiryLabel}',
                                style: theme.textTheme.labelSmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: c.code));
                          showAppSnackBar(
                            context,
                            'تم نسخ الكوبون ${c.code}.',
                            isSuccess: true,
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 15),
                        label: const Text('نسخ'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
