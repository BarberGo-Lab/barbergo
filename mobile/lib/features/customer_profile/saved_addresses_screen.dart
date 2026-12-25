import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key});

  Future<void> _openEditor(
    BuildContext context,
    MockAppStore store, {
    SavedAddress? existing,
  }) async {
    final TextEditingController labelCtrl =
        TextEditingController(text: existing?.label ?? 'المنزل الجديد');
    final TextEditingController districtCtrl =
        TextEditingController(text: existing?.district ?? 'مدينة نصر');
    final TextEditingController addrCtrl = TextEditingController(
      text: existing?.formattedAddress ?? '',
    );
    final TextEditingController notesCtrl =
        TextEditingController(text: existing?.notes ?? '');
    Offset pin = const Offset(0.62, 0.45);
    bool isDefault = existing?.isDefault ?? false;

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  existing == null ? 'إضافة عنوان جديد' : 'تعديل العنوان',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                MockCairoMap(
                  height: 140,
                  borderRadius: BorderRadius.circular(14),
                  userPosition: pin,
                  showDistrictLabels: false,
                  onTapMap: (Offset p) => setLocal(() => pin = p),
                ),
                const SizedBox(height: 4),
                Text(
                  'اضغط على الخريطة لتحديد الموقع (lat: ${(29.9 + pin.dy * 0.25).toStringAsFixed(4)}, lng: ${(31.15 + pin.dx * 0.35).toStringAsFixed(4)})',
                  style: Theme.of(ctx).textTheme.labelSmall,
                ),
                const SizedBox(height: 12),
                AppTextField(controller: labelCtrl, label: 'التسمية (منزل/عمل)'),
                const SizedBox(height: 10),
                AppTextField(controller: districtCtrl, label: 'الحي / المنطقة'),
                const SizedBox(height: 10),
                AppTextField(controller: addrCtrl, label: 'العنوان بالتفصيل'),
                const SizedBox(height: 10),
                AppTextField(controller: notesCtrl, label: 'ملاحظات (اختياري)'),
                CheckboxListTile(
                  value: isDefault,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تعيين كعنوان افتراضي'),
                  onChanged: (bool? v) => setLocal(() => isDefault = v ?? false),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'حفظ العنوان',
                  goldAccent: true,
                  onPressed: () {
                    if (addrCtrl.text.trim().isEmpty) {
                      showAppSnackBar(ctx, 'أدخل العنوان التفصيلي.', isError: true);
                      return;
                    }
                    store.saveAddress(
                      SavedAddress(
                        id: existing?.id ?? '',
                        label: labelCtrl.text.trim(),
                        district: districtCtrl.text.trim(),
                        formattedAddress: addrCtrl.text.trim(),
                        lat: 29.9 + pin.dy * 0.25,
                        lng: 31.15 + pin.dx * 0.35,
                        notes: notesCtrl.text.trim(),
                        isDefault: isDefault,
                      ),
                      isNew: existing == null,
                    );
                    Navigator.pop(ctx);
                    showAppSnackBar(
                      context,
                      'تم حفظ العنوان بنجاح.',
                      isSuccess: true,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<SavedAddress> list = store.addresses;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('العناوين المحفوظة')),
      body: StateViewWrapper(
        isEmpty: list.isEmpty,
        emptyIcon: Icons.location_off_outlined,
        emptyTitle: 'لا توجد عناوين محفوظة',
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, int i) {
            final SavedAddress addr = list[i];
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: addr.isDefault
                      ? AppColors.gold
                      : theme.colorScheme.outline,
                  width: addr.isDefault ? 1.8 : 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(Icons.location_on_rounded,
                            color: AppColors.gold),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${addr.label} — ${addr.district}',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        if (addr.isDefault)
                          const StatusPill(
                            label: 'افتراضي',
                            color: AppColors.success,
                            compact: true,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(addr.formattedAddress, style: theme.textTheme.bodySmall),
                    if (addr.notes.isNotEmpty)
                      Text('ملاحظة: ${addr.notes}',
                          style: theme.textTheme.labelSmall),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: <Widget>[
                        if (!addr.isDefault)
                          TextButton(
                            onPressed: () => store.setDefaultAddress(addr.id),
                            child: const Text('تعيين كافتراضي'),
                          ),
                        TextButton(
                          onPressed: () =>
                              _openEditor(context, store, existing: addr),
                          child: const Text('تعديل'),
                        ),
                        if (list.length > 1)
                          TextButton(
                            onPressed: () => store.deleteAddress(addr.id),
                            child: const Text('حذف',
                                style: TextStyle(color: AppColors.error)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.charcoal,
        onPressed: () => _openEditor(context, store),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('إضافة عنوان'),
      ),
    );
  }
}
