import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class OfferDetailsScreen extends StatelessWidget {
  const OfferDetailsScreen({super.key, this.offerId});
  final String? offerId;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final PromoOffer offer = store.allOffers.firstWhere(
      (PromoOffer o) => o.id == offerId,
      orElse: () => store.allOffers.first,
    );
    final Salon? salon = store.salonById(offer.salonId);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل العرض')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          MockVisualBanner(
            paletteIndex: offer.paletteIndex,
            icon: Icons.local_offer_rounded,
            height: 200,
            iconSize: 52,
            borderRadius: BorderRadius.circular(22),
            topStartBadge: StatusPill(
              label: offer.badge,
              color: AppColors.goldLight,
            ),
          ),
          const SizedBox(height: 18),
          Text(offer.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(offer.subtitle, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.confirmation_number_outlined,
                  color: AppColors.gold),
              title: const Text('كود الخصم المرتبط'),
              subtitle: Text(
                offer.couponCode,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: AppColors.gold,
                ),
              ),
              trailing: TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: offer.couponCode));
                  showAppSnackBar(
                    context,
                    'تم نسخ الكوبون ${offer.couponCode}.',
                    isSuccess: true,
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text('نسخ'),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_available_outlined),
              title: const Text('صلاحية العرض'),
              subtitle: Text(offer.validUntilLabel),
            ),
          ),
          if (salon != null) ...<Widget>[
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: Text(salon.name),
                subtitle: Text(salon.address),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.salonDetails,
                  arguments: salon.id,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'استخدم العرض واحجز الآن',
            goldAccent: true,
            onPressed: () {
              store.startBooking(salonId: offer.salonId);
              store.applyCoupon(offer.couponCode);
              Navigator.of(context).pushNamed(AppRoutes.selectServices);
            },
          ),
        ],
      ),
    );
  }
}
