import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_store_scope.dart';
import '../../../core/widgets/app_buttons_and_inputs.dart';
import '../../../mock/models/app_models.dart';

const List<String> kSalonCategories = <String>[
  'الكل',
  'قص شعر',
  'لحية',
  'كيرلي',
  'عناية بالبشرة',
  'باقة عريس',
  'أطفال',
];

Future<void> showSalonFilterSheet(BuildContext context) async {
  final SearchFilter initial = AppStoreScope.read(context).searchFilter;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext ctx) => _SalonFilterSheet(initial: initial),
  );
}

class _SalonFilterSheet extends StatefulWidget {
  const _SalonFilterSheet({required this.initial});
  final SearchFilter initial;

  @override
  State<_SalonFilterSheet> createState() => _SalonFilterSheetState();
}

class _SalonFilterSheetState extends State<_SalonFilterSheet> {
  late SearchFilter _f = widget.initial;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SafeArea(
      child: DraggableScrollableSheet(
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        minChildSize: 0.5,
        expand: false,
        builder: (BuildContext context, ScrollController scroll) {
          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text('فلاتر البحث المتقدمة',
                          style: theme.textTheme.titleLarge),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _f = const SearchFilter()),
                      child: const Text('إعادة ضبط'),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  controller: scroll,
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    Text('الترتيب حسب', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <String>[
                        'الأقرب',
                        'الأعلى تقييماً',
                        'الأقل سعراً',
                      ].map((String s) {
                        return ChoiceChip(
                          label: Text(s),
                          selected: _f.sortBy == s,
                          onSelected: (_) =>
                              setState(() => _f = _f.copyWith(sortBy: s)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Text('التصنيف', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kSalonCategories.map((String c) {
                        return ChoiceChip(
                          label: Text(c),
                          selected: _f.category == c,
                          onSelected: (_) =>
                              setState(() => _f = _f.copyWith(category: c)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text('الحد الأقصى لبداية السعر',
                              style: theme.textTheme.titleSmall),
                        ),
                        Text('${_f.maxPrice.round()} ج.م'),
                      ],
                    ),
                    Slider(
                      value: _f.maxPrice,
                      min: 80,
                      max: 600,
                      divisions: 26,
                      onChanged: (double v) =>
                          setState(() => _f = _f.copyWith(maxPrice: v)),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text('المسافة القصوى',
                              style: theme.textTheme.titleSmall),
                        ),
                        Text('${_f.maxDistanceKm.round()} كم'),
                      ],
                    ),
                    Slider(
                      value: _f.maxDistanceKm,
                      min: 1,
                      max: 15,
                      divisions: 14,
                      onChanged: (double v) =>
                          setState(() => _f = _f.copyWith(maxDistanceKm: v)),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text('الحد الأدنى للتقييم',
                              style: theme.textTheme.titleSmall),
                        ),
                        Text(_f.minRating == 0
                            ? 'الكل'
                            : '${_f.minRating.toStringAsFixed(1)}+ ★'),
                      ],
                    ),
                    Slider(
                      value: _f.minRating,
                      min: 0,
                      max: 5,
                      divisions: 10,
                      onChanged: (double v) =>
                          setState(() => _f = _f.copyWith(minRating: v)),
                    ),
                    const Divider(height: 24),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('متاح اليوم (Available Today)'),
                      value: _f.availableTodayOnly,
                      onChanged: (bool v) =>
                          setState(() => _f = _f.copyWith(availableTodayOnly: v)),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('مفتوح الآن فقط'),
                      value: _f.openNowOnly,
                      onChanged: (bool v) =>
                          setState(() => _f = _f.copyWith(openNowOnly: v)),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('يدعم الخدمة المنزلية'),
                      value: _f.homeServiceOnly,
                      onChanged: (bool v) =>
                          setState(() => _f = _f.copyWith(homeServiceOnly: v)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: PrimaryButton(
                  label: 'تطبيق الفلاتر',
                  onPressed: () {
                    AppStoreScope.read(context).updateSearchFilter(_f);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
