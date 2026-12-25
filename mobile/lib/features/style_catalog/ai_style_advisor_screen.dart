import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

/// مستشار القصات الذكي (المرحلة الثانية — اقتراح محاكى من الكتالوج).
class AiStyleAdvisorScreen extends StatefulWidget {
  const AiStyleAdvisorScreen({super.key});

  @override
  State<AiStyleAdvisorScreen> createState() => _AiStyleAdvisorScreenState();
}

class _AiStyleAdvisorScreenState extends State<AiStyleAdvisorScreen> {
  String _face = 'بيضاوي';
  String _hair = 'ويفي';
  String _vibe = 'الكل';

  static const List<String> _faces = <String>[
    'بيضاوي',
    'مربع',
    'دائري',
    'ماسي',
    'مستطيل',
    'قلب',
  ];
  static const List<String> _hairs = <String>[
    'ناعم',
    'ويفي',
    'كيرلي',
    'كثيف',
    'خفيف',
  ];
  static const List<String> _vibes = <String>[
    'الكل',
    'فيد',
    'عصري',
    'كلاسيك',
    'عريس',
  ];

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final ThemeData theme = Theme.of(context);

    final List<CatalogStyle> matched = store.catalogStyles.where((CatalogStyle s) {
      final bool faceOk = s.suitableFaces.contains(_face);
      final bool hairOk = s.suitableHairTypes.contains(_hair);
      final bool vibeOk = _vibe == 'الكل' || s.category == _vibe;
      return faceOk && hairOk && vibeOk;
    }).toList();

    final List<CatalogStyle> suggestions =
        matched.isNotEmpty ? matched : store.catalogStyles.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: <Widget>[
            Flexible(
              child: Text('مستشار القصات الذكي', overflow: TextOverflow.ellipsis),
            ),
            SizedBox(width: 8),
            PhaseTwoBadge(),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: <Widget>[
                Icon(Icons.auto_awesome_rounded, color: AppColors.gold),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'اختر مواصفات وجهك وشعرك ليقترح لك المستشار أنسب القصات من الكتالوج (محاكاة محلية).',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('1. شكل الوجه', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _faces
                .map((String f) => ChoiceChip(
                      label: Text(f),
                      selected: _face == f,
                      onSelected: (_) => setState(() => _face = f),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          Text('2. نوع الشعر', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _hairs
                .map((String h) => ChoiceChip(
                      label: Text(h),
                      selected: _hair == h,
                      onSelected: (_) => setState(() => _hair = h),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          Text('3. الأسلوب المفضّل', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _vibes
                .map((String v) => ChoiceChip(
                      label: Text(v),
                      selected: _vibe == v,
                      onSelected: (_) => setState(() => _vibe = v),
                    ))
                .toList(),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'أفضل الترشيحات لك (${suggestions.length})',
            subtitle: matched.isEmpty
                ? 'عرض أقرب بدائل مقترحة'
                : 'مطابقة للوجه $_face والشعر $_hair',
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: suggestions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (_, int i) => StyleCatalogCard(
              style: suggestions[i],
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.styleDetails,
                arguments: suggestions[i].id,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
