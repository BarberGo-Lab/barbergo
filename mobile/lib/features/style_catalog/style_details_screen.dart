import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class StyleDetailsScreen extends StatelessWidget {
  const StyleDetailsScreen({super.key, this.styleId});
  final String? styleId;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final CatalogStyle style =
        store.styleById(styleId) ?? store.catalogStyles.first;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل القصة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          MockVisualBanner(
            paletteIndex: style.paletteIndex,
            icon: style.icon,
            height: 240,
            iconSize: 64,
            borderRadius: BorderRadius.circular(24),
            topStartBadge: StatusPill(
              label: style.category,
              color: AppColors.goldLight,
            ),
          ),
          const SizedBox(height: 18),
          Text(style.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              StatusPill(
                label:
                    'المدة المقترحة: ${AppFormatters.duration(style.recommendedDurationMin)}',
                color: AppColors.gold,
                icon: Icons.schedule_rounded,
              ),
              for (final String tag in style.tags)
                StatusPill(
                  label: tag,
                  color: theme.colorScheme.onSurfaceVariant,
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(style.description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('أشكال الوجه المناسبة', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: style.suitableFaces
                        .map((String f) => Chip(label: Text(f)))
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  Text('أنواع الشعر المناسبة', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: style.suitableHairTypes
                        .map((String h) => Chip(label: Text(h)))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PrimaryButton(
            label: 'احجز بهذه القصة',
            icon: Icons.content_cut_rounded,
            goldAccent: true,
            onPressed: () {
              store.startBooking(catalogStyleId: style.id);
              showAppSnackBar(
                context,
                'تم إرفاق "${style.title}" في ملف القصة (Style Brief).',
                isSuccess: true,
              );
              Navigator.of(context).pushNamed(AppRoutes.selectServices);
            },
          ),
        ),
      ),
    );
  }
}
