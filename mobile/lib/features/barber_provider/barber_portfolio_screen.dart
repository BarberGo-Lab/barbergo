import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class BarberPortfolioScreen extends StatelessWidget {
  const BarberPortfolioScreen({super.key});

  Future<void> _addItem(BuildContext context, MockAppStore store) async {
    final TextEditingController titleCtrl = TextEditingController();
    String cat = 'فيد';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setLocal) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            4,
            16,
            MediaQuery.viewInsetsOf(ctx).bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('إضافة عمل جديد للمعرض (محاكاة)',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              AppTextField(
                controller: titleCtrl,
                label: 'عنوان القصة / العمل',
                hint: 'مثال: هاي سكين فيد نظيف',
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: const <String>['فيد', 'عصري', 'كلاسيك', 'كيرلي', 'عريس']
                    .map((String c) => ChoiceChip(
                          label: Text(c),
                          selected: cat == c,
                          onSelected: (_) => setLocal(() => cat = c),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'نشر في المعرض',
                goldAccent: true,
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  store.addPortfolioItem(
                    store.activeBarber.id,
                    PortfolioItem(
                      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                      title: titleCtrl.text.trim(),
                      category: cat,
                      paletteIndex: store.activeBarber.portfolio.length + 1,
                      icon: Icons.content_cut_rounded,
                      likes: 1,
                    ),
                  );
                  Navigator.pop(ctx);
                  showAppSnackBar(
                    context,
                    'تمت إضافة العمل إلى معرضك بنجاح.',
                    isSuccess: true,
                  );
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
    final List<PortfolioItem> items = store.activeBarber.portfolio;

    return Scaffold(
      appBar: AppBar(title: const Text('معرض الأعمال (Portfolio)')),
      body: StateViewWrapper(
        skeletonKind: SkeletonKind.grid,
        isEmpty: items.isEmpty,
        emptyIcon: Icons.photo_library_outlined,
        emptyTitle: 'معرض أعمالك فارغ',
        emptySubtitle: 'أضف صوراً لأفضل قصاتك لجذب المزيد من العملاء.',
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.88,
          ),
          itemBuilder: (_, int i) {
            final PortfolioItem item = items[i];
            return MockVisualBanner(
              paletteIndex: item.paletteIndex,
              icon: item.icon,
              iconSize: 34,
              topEndBadge: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(30, 30),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.delete_outline, size: 16),
                onPressed: () =>
                    store.deletePortfolioItem(store.activeBarber.id, item.id),
              ),
              bottomWidget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                  Text(
                    '${item.category} • ${item.likes} إعجاب',
                    style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.charcoal,
        onPressed: () => _addItem(context, store),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('إضافة عمل'),
      ),
    );
  }
}
