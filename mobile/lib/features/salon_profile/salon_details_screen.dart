import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class SalonDetailsScreen extends StatefulWidget {
  const SalonDetailsScreen({super.key, this.salonId});
  final String? salonId;

  @override
  State<SalonDetailsScreen> createState() => _SalonDetailsScreenState();
}

class _SalonDetailsScreenState extends State<SalonDetailsScreen> {
  int _galleryIdx = 0;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Salon salon =
        store.salonById(widget.salonId) ?? store.allSalons.first;
    final List<BarberService> services = store.servicesForSalon(salon.id);
    final List<Barber> barbers = store.barbersForSalon(salon.id);
    final List<Review> reviews = store.reviewsForSalon(salon.id);
    final bool isFav = store.isFavoriteSalon(salon.id);
    final ThemeData theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: StateViewWrapper(
          skeletonKind: SkeletonKind.detail,
          child: NestedScrollView(
            headerSliverBuilder: (BuildContext context, bool inner) => <Widget>[
              SliverAppBar(
                expandedHeight: 230,
                pinned: true,
                title: Text(salon.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                actions: <Widget>[
                  IconButton(
                    icon: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFav ? const Color(0xFFF87171) : null,
                    ),
                    onPressed: () => store.toggleFavoriteSalon(salon.id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRoutes.customerChat),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      PageView.builder(
                        itemCount: salon.galleryTitles.length,
                        onPageChanged: (int i) => setState(() => _galleryIdx = i),
                        itemBuilder: (_, int i) => MockVisualBanner(
                          paletteIndex: salon.paletteIndex + i,
                          icon: i == 0
                              ? Icons.storefront_rounded
                              : Icons.chair_alt_rounded,
                          iconSize: 48,
                          borderRadius: BorderRadius.zero,
                          label: salon.galleryTitles[i],
                        ),
                      ),
                      Positioned(
                        bottom: 12,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List<Widget>.generate(
                            salon.galleryTitles.length,
                            (int i) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _galleryIdx ? 20 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: i == _galleryIdx
                                    ? AppColors.gold
                                    : Colors.white54,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (!salon.isVisibleInSearch)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            'اشتراك هذا الصالون غير نشط حالياً — لا يقبل حجوزات جديدة مع بقاء الحجوزات المؤكدة قابلة للإتمام.',
                            style: TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          StatusPill(
                            label: salon.isOpenNow ? 'مفتوح الآن' : 'مغلق',
                            color: salon.isOpenNow
                                ? AppColors.success
                                : AppColors.error,
                          ),
                          StatusPill(
                            label:
                                '${AppFormatters.rating(salon.avgRating)} ★ (${salon.reviewsCount})',
                            color: AppColors.gold,
                          ),
                          if (salon.supportsHomeService)
                            const StatusPill(
                              label: 'يدعم الخدمة المنزلية',
                              color: AppColors.statusOnTheWay,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(salon.description, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 12),
                      _InfoRow(Icons.location_on_outlined, salon.address),
                      const SizedBox(height: 6),
                      _InfoRow(Icons.access_time_rounded, salon.workingHours),
                      const SizedBox(height: 6),
                      _InfoRow(Icons.phone_outlined, salon.phone),
                      const SizedBox(height: 14),
                      MockCairoMap(
                        height: 120,
                        borderRadius: BorderRadius.circular(16),
                        salons: <Salon>[salon],
                        selectedSalonId: salon.id,
                        showDistrictLabels: false,
                      ),
                    ],
                  ),
                ),
              ),
              const SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(
                  TabBar(
                    tabs: <Tab>[
                      Tab(text: 'الخدمات'),
                      Tab(text: 'الحلاقين'),
                      Tab(text: 'التقييمات'),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              children: <Widget>[
                // الخدمات
                ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: services.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, int i) {
                    final BarberService srv = services[i];
                    return ServiceCard(
                      service: srv,
                      onTap: !salon.isVisibleInSearch
                          ? null
                          : () {
                              store.startBooking(
                                salonId: salon.id,
                                serviceIds: <String>[srv.id],
                              );
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.selectServices);
                            },
                    );
                  },
                ),
                // الحلاقين
                ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: barbers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, int i) {
                    final Barber b = barbers[i];
                    return BarberCard(
                      barber: b,
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.barberProfile,
                        arguments: b.id,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    );
                  },
                ),
                // التقييمات الموثقة
                reviews.isEmpty
                    ? const Center(child: Text('لا توجد تقييمات موثّقة بعد.'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: reviews.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, int i) {
                          final Review r = reviews[i];
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(r.customerName,
                                            style: theme.textTheme.titleSmall),
                                      ),
                                      const StatusPill(
                                        label: 'تقييم موثّق',
                                        color: AppColors.success,
                                        compact: true,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 10,
                                    children: <Widget>[
                                      Text(
                                        'الصالون: ${r.salonRating}/5 ★',
                                        style: const TextStyle(
                                          color: AppColors.gold,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        'الحلاق (${store.barberById(r.barberId)?.name ?? ''}): ${r.barberRating}/5 ★',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(r.comment, style: theme.textTheme.bodyMedium),
                                  if (r.ownerReply != null) ...<Widget>[
                                    const SizedBox(height: 8),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.surfaceContainer,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'رد الصالون: ${r.ownerReply}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(top: BorderSide(color: theme.colorScheme.outline)),
            ),
            child: Row(
              children: <Widget>[
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('تبدأ الأسعار من', style: theme.textTheme.labelSmall),
                    Text(
                      AppFormatters.price(salon.startingPrice),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: PrimaryButton(
                    label: salon.isVisibleInSearch
                        ? 'احجز موعدك الآن'
                        : 'الحجز غير متاح',
                    goldAccent: true,
                    onPressed: !salon.isVisibleInSearch
                        ? null
                        : () {
                            store.startBooking(salonId: salon.id);
                            Navigator.of(context)
                                .pushNamed(AppRoutes.selectServices);
                          },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 17, color: AppColors.gold),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
      ],
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  const _TabBarDelegate(this.tabBar);
  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) => false;
}
