import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';
import 'widgets/salon_filter_sheet.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key, this.onSwitchTab});
  final ValueChanged<int>? onSwitchTab;

  void _pickAddress(BuildContext context, MockAppStore store) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('اختر العنوان النشط',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 10),
              for (final SavedAddress addr in store.addresses)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    addr.isDefault
                        ? Icons.location_on_rounded
                        : Icons.location_on_outlined,
                    color: addr.isDefault ? AppColors.gold : null,
                  ),
                  title: Text('${addr.label} — ${addr.district}'),
                  subtitle: Text(
                    addr.formattedAddress,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: addr.isDefault
                      ? const Icon(Icons.check_circle, color: AppColors.gold)
                      : null,
                  onTap: () {
                    store.setDefaultAddress(addr.id);
                    Navigator.pop(ctx);
                    showAppSnackBar(
                      context,
                      'تم تحديث موقع البحث إلى ${addr.district}.',
                    );
                  },
                ),
              const SizedBox(height: 8),
              SecondaryButton(
                label: 'إدارة العناوين المحفوظة',
                icon: Icons.add_location_alt_outlined,
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).pushNamed(AppRoutes.savedAddresses);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final ThemeData theme = Theme.of(context);
    final SavedAddress addr = store.defaultAddress;
    final Booking? activeBooking = store.activeCustomerBooking;
    final Booking? lastDone = store.lastCompletedCustomerBooking;
    final List<Salon> nearest = store.searchableSalons
      ..sort((Salon a, Salon b) => a.distanceKm.compareTo(b.distanceKm));
    final List<Salon> topRated = List<Salon>.from(store.searchableSalons)
      ..sort((Salon a, Salon b) => b.avgRating.compareTo(a.avgRating));
    final List<PromoOffer> offers =
        store.allOffers.where((PromoOffer o) => o.isActive).toList();

    return Scaffold(
      body: SafeArea(
        child: StateViewWrapper(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: <Widget>[
              // شريط العنوان العلوي والأيقونات
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _pickAddress(context, store),
                        child: Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                color: AppColors.gold,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'موقعك الحالي (${addr.label})',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  Row(
                                    children: <Widget>[
                                      Flexible(
                                        child: Text(
                                          '${addr.district}، القاهرة',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 18,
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
                    IconButton(
                      tooltip: 'المفضلة',
                      icon: const Icon(Icons.favorite_border_rounded),
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.favorites),
                    ),
                    Badge(
                      isLabelVisible: store.unreadNotificationsCount > 0,
                      label: Text('${store.unreadNotificationsCount}'),
                      child: IconButton(
                        tooltip: 'الإشعارات',
                        icon: const Icon(Icons.notifications_outlined),
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.notifications),
                      ),
                    ),
                  ],
                ),
              ),

              // شريط البحث + زر الخريطة
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.searchSalons),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: theme.colorScheme.outline),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.search_rounded,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'ابحث عن صالون، حي، أو خدمة...',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.salonsMap),
                      child: const Icon(Icons.map_outlined),
                    ),
                  ],
                ),
              ),

              // تحذير قيد عدم الحضور إذا وصل 3
              if (store.isCustomerRestrictedByNoShow)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Card(
                    color: AppColors.error.withValues(alpha: 0.12),
                    child: ListTile(
                      leading: const Icon(
                        Icons.block_rounded,
                        color: AppColors.error,
                      ),
                      title: const Text('تم تقييد الحجز الفوري مؤقتاً'),
                      subtitle: const Text(
                        'لتكرار عدم الحضور 3 مرات. اضغط لمعرفة التفاصيل.',
                      ),
                      onTap: () => Navigator.of(context)
                          .pushNamed(AppRoutes.noShowRestricted),
                    ),
                  ),
                ),

              // شريط الحجز النشط الحي (Uber-Style)
              if (activeBooking != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.of(context).pushNamed(
                      activeBooking.serviceType == ServiceType.homeService &&
                              activeBooking.status == BookingStatus.onTheWay
                          ? AppRoutes.homeTracking
                          : AppRoutes.liveQueue,
                      arguments: activeBooking.id,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[AppColors.charcoal, Color(0xFF2D251A)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.65),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '#${activeBooking.queuePosition}',
                              style: const TextStyle(
                                color: AppColors.charcoal,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'دورك النشط • ${activeBooking.status.labelAr}',
                                  style: const TextStyle(
                                    color: AppColors.goldLight,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${store.barberById(activeBooking.barberId)?.name ?? ''} • ${AppFormatters.time12(activeBooking.effectiveStartTime)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: AppColors.goldLight,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // العروض والبانرات
              if (offers.isNotEmpty) ...<Widget>[
                const SizedBox(height: 16),
                SizedBox(
                  height: 146,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: offers.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, int i) {
                      final PromoOffer offer = offers[i];
                      return SizedBox(
                        width: 286,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.offerDetails,
                            arguments: offer.id,
                          ),
                          child: MockVisualBanner(
                            paletteIndex: offer.paletteIndex,
                            icon: Icons.local_offer_rounded,
                            iconSize: 28,
                            borderRadius: BorderRadius.circular(18),
                            topStartBadge: StatusPill(
                              label: offer.badge,
                              color: AppColors.goldLight,
                              compact: true,
                            ),
                            bottomWidget: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  offer.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  offer.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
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
              ],

              // فئات الخدمات
              const SizedBox(height: 18),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: kSalonCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, int i) {
                    final String cat = kSalonCategories[i];
                    return ActionChip(
                      label: Text(cat),
                      onPressed: () {
                        store.updateSearchFilter(
                          store.searchFilter.copyWith(category: cat),
                        );
                        Navigator.of(context).pushNamed(AppRoutes.searchSalons);
                      },
                    );
                  },
                ),
              ),

              // بطاقة "احجز نفس قصتي الأخيرة" (Rebook Last Cut من التحليل)
              if (lastDone != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.history_rounded,
                              color: AppColors.gold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text('احجز نفس قصتي الأخيرة',
                                    style: theme.textTheme.titleSmall),
                                Text(
                                  '${store.barberById(lastDone.barberId)?.name ?? ''} • ${servicesSummaryFor(store, lastDone.serviceIds)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            onPressed: () {
                              store.rebookFromBooking(lastDone);
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.selectDateTime);
                            },
                            child: const Text('إعادة الحجز',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // اختصارات سريعة: مستشار القصات + قائمة الانتظار الذكية + أرشيف القصات
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _QuickPill(
                        icon: Icons.auto_awesome_rounded,
                        label: 'مستشار القصات',
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.aiStyleAdvisor),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickPill(
                        icon: Icons.notifications_paused_outlined,
                        label: 'قائمة الانتظار',
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.smartWaitlist),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickPill(
                        icon: Icons.photo_library_outlined,
                        label: 'أرشيف قصاتي',
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.styleArchive),
                      ),
                    ),
                  ],
                ),
              ),

              // أقرب الصالونات
              SectionHeader(
                title: 'أقرب الصالونات إليك',
                subtitle: 'مرتّبة بالمسافة من ${addr.district}',
                actionLabel: 'عرض الكل',
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                onAction: () =>
                    Navigator.of(context).pushNamed(AppRoutes.searchSalons),
              ),
              SizedBox(
                height: 236,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: nearest.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, int i) {
                    final Salon salon = nearest[i];
                    return SizedBox(
                      width: 248,
                      child: SalonCard(
                        salon: salon,
                        compact: true,
                        isFavorite: store.isFavoriteSalon(salon.id),
                        onToggleFavorite: () =>
                            store.toggleFavoriteSalon(salon.id),
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.salonDetails,
                          arguments: salon.id,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // كتالوج القصات السريع
              SectionHeader(
                title: 'اختر إطلالتك من الكتالوج',
                subtitle: 'قصات جاهزة للربط مباشرة بحجزك',
                actionLabel: 'الكتالوج',
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                onAction: () {
                  if (onSwitchTab != null) {
                    onSwitchTab!(1);
                  } else {
                    Navigator.of(context).pushNamed(AppRoutes.styleCatalog);
                  }
                },
              ),
              SizedBox(
                height: 170,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: store.catalogStyles.take(5).length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (_, int i) {
                    final CatalogStyle st = store.catalogStyles[i];
                    return SizedBox(
                      width: 146,
                      child: StyleCatalogCard(
                        style: st,
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.styleDetails,
                          arguments: st.id,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // الأعلى تقييماً
              SectionHeader(
                title: 'الأعلى تقييماً في القاهرة',
                subtitle: 'تقييمات موثّقة من حجوزات مكتملة فقط',
                actionLabel: 'الخريطة',
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                onAction: () =>
                    Navigator.of(context).pushNamed(AppRoutes.salonsMap),
              ),
              for (final Salon salon in topRated.take(3))
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: SalonCard(
                    salon: salon,
                    isFavorite: store.isFavoriteSalon(salon.id),
                    onToggleFavorite: () => store.toggleFavoriteSalon(salon.id),
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.salonDetails,
                      arguments: salon.id,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickPill extends StatelessWidget {
  const _QuickPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            children: <Widget>[
              Icon(icon, size: 20, color: AppColors.gold),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
