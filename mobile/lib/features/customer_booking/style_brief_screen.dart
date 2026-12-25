import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

/// تخصيص القصة (Style Brief) — اختيار من الكتالوج أو محاكاة رفع صورة مضغوطة <= 500KB + ملاحظات.
class StyleBriefScreen extends StatefulWidget {
  const StyleBriefScreen({super.key});

  @override
  State<StyleBriefScreen> createState() => _StyleBriefScreenState();
}

class _StyleBriefScreenState extends State<StyleBriefScreen> {
  final TextEditingController _notesCtrl = TextEditingController();
  bool _compressing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String notes = AppStoreScope.read(context).draft.notes;
    if (_notesCtrl.text.isEmpty && notes.isNotEmpty) _notesCtrl.text = notes;
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _simulateUpload() async {
    setState(() => _compressing = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final store = AppStoreScope.read(context);
    store.updateDraft(
      store.draft.copyWith(
        referenceImageLabel: 'my_reference_cut.jpg',
        referenceCompressedKb: 310,
      ),
    );
    setState(() => _compressing = false);
    showAppSnackBar(
      context,
      'تم ضغط الصورة تلقائياً من 1.8 MB إلى 310 KB (ضمن حد 500 KB).',
      isSuccess: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final BookingDraft draft = store.draft;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('تخصيص القصة (Style Brief)')),
      body: Column(
        children: <Widget>[
          const BookingStepIndicator(
            currentStep: 5,
            label: 'ساعد الحلاق على فهم قصتك بدقة قبل وصولك (اختياري)',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              children: <Widget>[
                const BookingHoldBanner(),
                const SizedBox(height: 16),
                Text('1. اختر قصة من الكتالوج', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SizedBox(
                  height: 170,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: store.catalogStyles.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, int i) {
                      final CatalogStyle st = store.catalogStyles[i];
                      final bool selected = draft.catalogStyleId == st.id;
                      return SizedBox(
                        width: 142,
                        child: StyleCatalogCard(
                          style: st,
                          selected: selected,
                          onTap: () => store.updateDraft(
                            selected
                                ? draft.copyWith(clearCatalogStyle: true)
                                : draft.copyWith(catalogStyleId: st.id),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Text('2. أو أرفق صورة مرجعية (محاكاة)',
                    style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: draft.referenceImageLabel != null
                        ? Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.image_rounded,
                                  color: AppColors.success,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      draft.referenceImageLabel!,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    Text(
                                      'تم الضغط محلياً: 1.8 MB ← ${draft.referenceCompressedKb ?? 310} KB (≤ 500 KB)',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => store.updateDraft(
                                  draft.copyWith(clearReferenceImage: true),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: <Widget>[
                              const Icon(
                                Icons.cloud_upload_outlined,
                                size: 34,
                                color: AppColors.gold,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'تُضغط الصورة تلقائياً على الجهاز بحد أقصى 500 KB',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 10),
                              SecondaryButton(
                                label: _compressing
                                    ? 'جارٍ الضغط والرفع...'
                                    : 'اختيار صورة من المعرض (محاكاة)',
                                icon: Icons.add_photo_alternate_outlined,
                                onPressed: _compressing ? null : _simulateUpload,
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('3. ملاحظات نصية للحلاق', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                AppTextField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  hint: 'مثال: تدريج خفيف من الجوانب، عدم تقصير الأعلى، تحديد لحية بدرجة 2...',
                  onChanged: (String v) =>
                      store.updateDraft(draft.copyWith(notes: v)),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: <Widget>[
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.bookingSummary),
                child: const Text('تخطي'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  label: 'التالي: ملخص الحجز',
                  goldAccent: true,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.bookingSummary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
