import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';
import 'widgets/salon_filter_sheet.dart';

class SearchSalonsScreen extends StatefulWidget {
  const SearchSalonsScreen({super.key});

  @override
  State<SearchSalonsScreen> createState() => _SearchSalonsScreenState();
}

class _SearchSalonsScreenState extends State<SearchSalonsScreen> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String q = AppStoreScope.read(context).searchFilter.query;
    if (_ctrl.text != q) _ctrl.text = q;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final SearchFilter f = store.searchFilter;
    final List<Salon> results = store.filteredSalons();
    final int hiddenExpired = store.allSalons
        .where((Salon s) =>
            s.approvalStatus == ApprovalStatus.approved &&
            s.subscriptionStatus != SubscriptionStatus.active)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('البحث عن صالونات'),
        actions: <Widget>[
          IconButton(
            tooltip: 'عرض الخريطة',
            icon: const Icon(Icons.map_outlined),
            onPressed: () =>
                Navigator.of(context).pushReplacementNamed(AppRoutes.salonsMap),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: AppTextField(
                    controller: _ctrl,
                    hint: 'اسم الصالون أو الحي أو الخدمة...',
                    prefixIcon: Icons.search_rounded,
                    suffixIcon: _ctrl.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _ctrl.clear();
                              store.updateSearchFilter(f.copyWith(query: ''));
                            },
                          ),
                    onChanged: (String v) =>
                        store.updateSearchFilter(f.copyWith(query: v)),
                  ),
                ),
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible: f.activeCount > 0,
                  label: Text('${f.activeCount}'),
                  child: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => showSalonFilterSheet(context),
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                for (final String sort in <String>[
                  'الأقرب',
                  'الأعلى تقييماً',
                  'الأقل سعراً',
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(sort),
                      selected: f.sortBy == sort,
                      onSelected: (_) =>
                          store.updateSearchFilter(f.copyWith(sortBy: sort)),
                    ),
                  ),
                FilterChip(
                  label: const Text('متاح اليوم'),
                  selected: f.availableTodayOnly,
                  onSelected: (bool v) => store.updateSearchFilter(
                    f.copyWith(availableTodayOnly: v),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('خدمة منزلية'),
                  selected: f.homeServiceOnly,
                  onSelected: (bool v) =>
                      store.updateSearchFilter(f.copyWith(homeServiceOnly: v)),
                ),
              ],
            ),
          ),
          if (hiddenExpired > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'تم إخفاء $hiddenExpired صالون منتهي الاشتراك تلقائياً (يمكن تجربته من لوحة الأدمن).',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: StateViewWrapper(
              isEmpty: results.isEmpty,
              emptyIcon: Icons.search_off_rounded,
              emptyTitle: 'لا توجد صالونات مطابقة',
              emptySubtitle: 'جرّب تغيير كلمات البحث أو تخفيف الفلاتر المحددة.',
              emptyActionLabel: 'مسح جميع الفلاتر',
              onEmptyAction: () {
                _ctrl.clear();
                store.resetSearchFilter();
              },
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: results.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, int i) {
                  final Salon salon = results[i];
                  return SalonCard(
                    salon: salon,
                    isFavorite: store.isFavoriteSalon(salon.id),
                    onToggleFavorite: () => store.toggleFavoriteSalon(salon.id),
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.salonDetails,
                      arguments: salon.id,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
