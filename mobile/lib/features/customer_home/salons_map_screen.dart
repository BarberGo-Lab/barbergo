import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';
import 'widgets/salon_filter_sheet.dart';

class SalonsMapScreen extends StatefulWidget {
  const SalonsMapScreen({super.key});

  @override
  State<SalonsMapScreen> createState() => _SalonsMapScreenState();
}

class _SalonsMapScreenState extends State<SalonsMapScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Salon> salons = store.filteredSalons();
    final Salon? selected = salons.cast<Salon?>().firstWhere(
          (Salon? s) => s?.id == _selectedId,
          orElse: () => salons.isEmpty ? null : salons.first,
        );
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('خريطة الصالونات'),
        actions: <Widget>[
          IconButton(
            tooltip: 'فلاتر',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => showSalonFilterSheet(context),
          ),
          IconButton(
            tooltip: 'عرض القائمة',
            icon: const Icon(Icons.view_list_rounded),
            onPressed: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.searchSalons),
          ),
        ],
      ),
      body: StateViewWrapper(
        isEmpty: salons.isEmpty,
        emptyIcon: Icons.location_off_outlined,
        emptyTitle: 'لا توجد صالونات في هذا النطاق',
        emptySubtitle: 'جرّب توسيع المسافة من الفلاتر.',
        emptyActionLabel: 'إعادة ضبط الفلاتر',
        onEmptyAction: store.resetSearchFilter,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: MockCairoMap(
                height: double.infinity,
                salons: salons,
                selectedSalonId: selected?.id,
                onSelectSalon: (Salon s) => setState(() => _selectedId = s.id),
              ),
            ),
            PositionedDirectional(
              top: 12,
              start: 12,
              end: 12,
              child: SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: <Widget>[
                    FilterChip(
                      label: const Text('مفتوح الآن'),
                      selected: store.searchFilter.openNowOnly,
                      onSelected: (bool v) => store.updateSearchFilter(
                        store.searchFilter.copyWith(openNowOnly: v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('متاح اليوم'),
                      selected: store.searchFilter.availableTodayOnly,
                      onSelected: (bool v) => store.updateSearchFilter(
                        store.searchFilter.copyWith(availableTodayOnly: v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('خدمة منزلية'),
                      selected: store.searchFilter.homeServiceOnly,
                      onSelected: (bool v) => store.updateSearchFilter(
                        store.searchFilter.copyWith(homeServiceOnly: v),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (selected != null)
              PositionedDirectional(
                bottom: 16,
                start: 16,
                end: 16,
                child: SafeArea(
                  top: false,
                  child: Card(
                    elevation: 6,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.salonDetails,
                        arguments: selected.id,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: <Widget>[
                            MockVisualBanner(
                              paletteIndex: selected.paletteIndex,
                              width: 82,
                              height: 82,
                              iconSize: 24,
                              icon: Icons.storefront_rounded,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    selected.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${selected.district} • ${AppFormatters.distance(selected.distanceKm)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    children: <Widget>[
                                      StatusPill(
                                        label: '${AppFormatters.rating(selected.avgRating)} ★',
                                        color: AppColors.gold,
                                        compact: true,
                                      ),
                                      StatusPill(
                                        label:
                                            'من ${AppFormatters.price(selected.startingPrice)}',
                                        color: AppColors.success,
                                        compact: true,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                              ),
                              onPressed: () {
                                store.startBooking(salonId: selected.id);
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.selectServices);
                              },
                              child: const Text('احجز'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
