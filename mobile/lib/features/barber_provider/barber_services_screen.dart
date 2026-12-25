import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class BarberServicesScreen extends StatelessWidget {
  const BarberServicesScreen({super.key});

  Future<void> _openEditor(
    BuildContext context,
    MockAppStore store, {
    BarberService? existing,
  }) async {
    final TextEditingController nameCtrl =
        TextEditingController(text: existing?.name ?? '');
    final TextEditingController descCtrl =
        TextEditingController(text: existing?.description ?? '');
    final TextEditingController priceCtrl =
        TextEditingController(text: existing?.price.toString() ?? '120');
    final TextEditingController durCtrl =
        TextEditingController(text: existing?.durationMinutes.toString() ?? '30');
    String cat = existing?.category ?? 'قص شعر';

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
                  existing == null ? 'إضافة خدمة جديدة' : 'تعديل الخدمة',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                AppTextField(controller: nameCtrl, label: 'اسم الخدمة'),
                const SizedBox(height: 10),
                AppTextField(controller: descCtrl, label: 'وصف مختصر'),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppTextField(
                        controller: priceCtrl,
                        label: 'السعر (ج.م)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppTextField(
                        controller: durCtrl,
                        label: 'المدة (دقيقة)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: cat,
                  decoration: const InputDecoration(labelText: 'التصنيف'),
                  items: const <String>[
                    'قص شعر',
                    'لحية',
                    'عناية بالبشرة',
                    'باقة عريس',
                    'أطفال',
                  ]
                      .map((String c) =>
                          DropdownMenuItem<String>(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (String? v) {
                    if (v != null) setLocal(() => cat = v);
                  },
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'حفظ الخدمة',
                  goldAccent: true,
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    store.saveService(
                      BarberService(
                        id: existing?.id ?? '',
                        salonId: store.activeBarber.salonId,
                        name: nameCtrl.text.trim(),
                        description: descCtrl.text.trim().isEmpty
                            ? 'خدمة حلاقة احترافية'
                            : descCtrl.text.trim(),
                        category: cat,
                        price: int.tryParse(priceCtrl.text) ?? 120,
                        durationMinutes: int.tryParse(durCtrl.text) ?? 30,
                        isActive: existing?.isActive ?? true,
                      ),
                      isNew: existing == null,
                    );
                    Navigator.pop(ctx);
                    showAppSnackBar(
                      context,
                      'تم حفظ الخدمة (تظهر فوراً في صفحة الصالون).',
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
    final List<BarberService> services =
        store.servicesForSalon(store.activeBarber.salonId, activeOnly: false);

    return Scaffold(
      appBar: AppBar(title: const Text('إدارة الخدمات والأسعار')),
      body: StateViewWrapper(
        isEmpty: services.isEmpty,
        emptyTitle: 'لا توجد خدمات بعد',
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          itemCount: services.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, int i) {
            final BarberService srv = services[i];
            return ServiceCard(
              service: srv,
              onTap: () => _openEditor(context, store, existing: srv),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Switch(
                    value: srv.isActive,
                    onChanged: (bool v) =>
                        store.saveService(srv.copyWith(isActive: v)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.error, size: 20),
                    onPressed: () => store.deleteService(srv.id),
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
        onPressed: () => _openEditor(context, store),
        icon: const Icon(Icons.add_rounded),
        label: const Text('إضافة خدمة'),
      ),
    );
  }
}
