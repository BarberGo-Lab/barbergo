import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class OwnerBranchesScreen extends StatelessWidget {
  const OwnerBranchesScreen({super.key, this.embedded = false});
  final bool embedded;

  Future<void> _openEditor(
    BuildContext context,
    MockAppStore store, {
    SalonBranch? existing,
  }) async {
    final TextEditingController nameCtrl =
        TextEditingController(text: existing?.name ?? '');
    final TextEditingController districtCtrl =
        TextEditingController(text: existing?.district ?? 'مدينة نصر');
    final TextEditingController addrCtrl =
        TextEditingController(text: existing?.address ?? '');
    final TextEditingController phoneCtrl =
        TextEditingController(text: existing?.phone ?? '01098765432');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext ctx) => Padding(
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
                existing == null ? 'إضافة فرع جديد' : 'تعديل بيانات الفرع',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              AppTextField(controller: nameCtrl, label: 'اسم الفرع'),
              const SizedBox(height: 10),
              AppTextField(controller: districtCtrl, label: 'الحي / المنطقة'),
              const SizedBox(height: 10),
              AppTextField(controller: addrCtrl, label: 'العنوان'),
              const SizedBox(height: 10),
              AppTextField(controller: phoneCtrl, label: 'هاتف الاستقبال'),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'حفظ الفرع',
                goldAccent: true,
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  store.saveBranch(
                    SalonBranch(
                      id: existing?.id ?? '',
                      salonId: store.ownerSalon.id,
                      name: nameCtrl.text.trim(),
                      district: districtCtrl.text.trim(),
                      address: addrCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      workingHours: existing?.workingHours ?? '10:00 ص - 12:00 م',
                      isOpenNow: existing?.isOpenNow ?? true,
                      chairsCount: existing?.chairsCount ?? 5,
                    ),
                    isNew: existing == null,
                  );
                  Navigator.pop(ctx);
                  showAppSnackBar(context, 'تم حفظ بيانات الفرع.', isSuccess: true);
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
    final Salon salon = store.ownerSalon;
    final List<SalonBranch> branches = store.branches;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !embedded,
        title: const Text('الفروع ومعلومات الصالون'),
      ),
      body: StateViewWrapper(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 88),
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(salon.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(salon.description,
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Text('ساعات العمل: ${salon.workingHours}',
                        style: Theme.of(context).textTheme.labelSmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SectionHeader(title: 'الفروع المسجّلة (${branches.length})'),
            const SizedBox(height: 8),
            for (final SalonBranch br in branches)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(br.name,
                                  style: Theme.of(context).textTheme.titleSmall),
                            ),
                            Switch(
                              value: br.isOpenNow,
                              onChanged: (bool v) =>
                                  store.saveBranch(br.copyWith(isOpenNow: v)),
                            ),
                          ],
                        ),
                        Text('${br.district} — ${br.address}',
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: <Widget>[
                            StatusPill(
                              label: br.isOpenNow ? 'مفتوح' : 'مغلق',
                              color: br.isOpenNow
                                  ? AppColors.success
                                  : AppColors.error,
                              compact: true,
                            ),
                            StatusPill(
                              label: '${br.chairsCount} كراسي',
                              color: AppColors.gold,
                              compact: true,
                            ),
                          ],
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: () =>
                                _openEditor(context, store, existing: br),
                            child: const Text('تعديل'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.charcoal,
        onPressed: () => _openEditor(context, store),
        icon: const Icon(Icons.add_business_outlined),
        label: const Text('إضافة فرع'),
      ),
    );
  }
}
