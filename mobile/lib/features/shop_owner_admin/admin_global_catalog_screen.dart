import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class AdminGlobalCatalogScreen extends StatelessWidget {
  const AdminGlobalCatalogScreen({super.key, this.embedded = false});
  final bool embedded;

  Future<void> _addStyle(BuildContext context, MockAppStore store) async {
    final TextEditingController titleCtrl = TextEditingController();
    final TextEditingController durCtrl = TextEditingController(text: '35');
    String cat = 'فيد';
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setLocal) => AlertDialog(
          title: const Text('إضافة قصة للكتالوج العام'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppTextField(controller: titleCtrl, label: 'اسم القصة'),
              const SizedBox(height: 10),
              AppTextField(
                controller: durCtrl,
                label: 'المدة المقترحة (دقيقة)',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: cat,
                decoration: const InputDecoration(labelText: 'التصنيف'),
                items: const <String>[
                  'فيد',
                  'عصري',
                  'كلاسيك',
                  'كيرلي',
                  'لحية',
                  'عريس',
                ]
                    .map((String c) =>
                        DropdownMenuItem<String>(value: c, child: Text(c)))
                    .toList(),
                onChanged: (String? v) {
                  if (v != null) setLocal(() => cat = v);
                },
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                store.saveCatalogStyle(
                  CatalogStyle(
                    id: '',
                    title: titleCtrl.text.trim(),
                    category: cat,
                    description: 'قصة مضافة من لوحة إدارة المنصة.',
                    tags: <String>[cat, 'جديد'],
                    recommendedDurationMin: int.tryParse(durCtrl.text) ?? 35,
                    suitableFaces: const <String>['بيضاوي', 'مربع'],
                    suitableHairTypes: const <String>['ناعم', 'ويفي'],
                    paletteIndex: store.catalogStyles.length,
                    icon: Icons.content_cut_rounded,
                  ),
                  isNew: true,
                );
                Navigator.pop(ctx);
                showAppSnackBar(
                  context,
                  'تمت إضافة القصة للكتالوج العام.',
                  isSuccess: true,
                );
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !embedded,
        title: const Text('إدارة كتالوج القصات العام'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        itemCount: store.catalogStyles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, int i) {
          final CatalogStyle st = store.catalogStyles[i];
          return Card(
            child: ListTile(
              leading: MockVisualBanner(
                paletteIndex: st.paletteIndex,
                icon: st.icon,
                width: 48,
                height: 48,
                iconSize: 20,
              ),
              title: Text(st.title),
              subtitle: Text('${st.category} • ${st.recommendedDurationMin} د'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                onPressed: () => store.deleteCatalogStyle(st.id),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.charcoal,
        onPressed: () => _addStyle(context, store),
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة قصة'),
      ),
    );
  }
}
