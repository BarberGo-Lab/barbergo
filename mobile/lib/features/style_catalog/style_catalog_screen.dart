import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class StyleCatalogScreen extends StatefulWidget {
  const StyleCatalogScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  State<StyleCatalogScreen> createState() => _StyleCatalogScreenState();
}

class _StyleCatalogScreenState extends State<StyleCatalogScreen> {
  String _query = '';
  String _category = 'الكل';

  static const List<String> _cats = <String>[
    'الكل',
    'فيد',
    'عصري',
    'كلاسيك',
    'كيرلي',
    'لحية',
    'عريس',
  ];

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final String q = _query.trim().toLowerCase();
    final List<CatalogStyle> items = store.catalogStyles.where((CatalogStyle s) {
      if (_category != 'الكل' && s.category != _category) return false;
      if (q.isEmpty) return true;
      return s.title.toLowerCase().contains(q) ||
          s.tags.any((String t) => t.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: const Text('كتالوج القصات العام'),
        actions: <Widget>[
          IconButton(
            tooltip: 'أرشيف قصاتي',
            icon: const Icon(Icons.photo_library_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.styleArchive),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.aiStyleAdvisor),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: <Color>[AppColors.charcoal, Color(0xFF3A2E1E)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.6),
                  ),
                ),
                child: const Row(
                  children: <Widget>[
                    Icon(Icons.auto_awesome_rounded,
                        color: AppColors.gold, size: 24),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'مستشار القصات الذكي (المرحلة 2)',
                            style: TextStyle(
                              color: AppColors.goldLight,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            'اقترح قصة مناسبة لشكل وجهك ونوع شعرك',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded,
                        color: AppColors.goldLight, size: 15),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppTextField(
              hint: 'ابحث عن قصة (مثال: فيد، كيرلي، عريس)...',
              prefixIcon: Icons.search_rounded,
              onChanged: (String v) => setState(() => _query = v),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _cats.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, int i) => ChoiceChip(
                label: Text(_cats[i]),
                selected: _category == _cats[i],
                onSelected: (_) => setState(() => _category = _cats[i]),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: StateViewWrapper(
              skeletonKind: SkeletonKind.grid,
              isEmpty: items.isEmpty,
              emptyIcon: Icons.style_outlined,
              emptyTitle: 'لا توجد قصات مطابقة',
              emptySubtitle: 'جرّب اختيار تصنيف آخر أو مسح البحث.',
              emptyActionLabel: 'عرض الكل',
              onEmptyAction: () => setState(() {
                _query = '';
                _category = 'الكل';
              }),
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (_, int i) {
                  final CatalogStyle st = items[i];
                  return StyleCatalogCard(
                    style: st,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.styleDetails,
                      arguments: st.id,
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
