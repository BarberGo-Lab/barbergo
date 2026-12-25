import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class OwnerTeamScreen extends StatelessWidget {
  const OwnerTeamScreen({super.key, this.embedded = false});
  final bool embedded;

  Future<void> _invite(BuildContext context, MockAppStore store) async {
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController specCtrl = TextEditingController();
    final TextEditingController commCtrl = TextEditingController(text: '40');
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('دعوة / إضافة حلاق جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppTextField(controller: nameCtrl, label: 'اسم الحلاق'),
              const SizedBox(height: 10),
              AppTextField(controller: specCtrl, label: 'التخصص'),
              const SizedBox(height: 10),
              AppTextField(
                controller: commCtrl,
                label: 'نسبة العمولة (%)',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              store.inviteBarber(
                salonId: store.ownerSalon.id,
                name: nameCtrl.text,
                specialty: specCtrl.text,
                commissionPercent: int.tryParse(commCtrl.text) ?? 40,
              );
              Navigator.pop(ctx);
              showAppSnackBar(
                context,
                'تمت إضافة الحلاق وإرسال دعوة الانضمام.',
                isSuccess: true,
              );
            },
            child: const Text('إرسال الدعوة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Barber> team = store.barbersForSalon(store.ownerSalon.id);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !embedded,
        title: const Text('فريق الحلاقين والعمولات'),
      ),
      body: StateViewWrapper(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          itemCount: team.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, int i) {
            final Barber b = team[i];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        MockAvatar(
                          name: b.name,
                          paletteIndex: b.paletteIndex,
                          radius: 24,
                          isOnline: b.isAvailable,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(b.name, style: theme.textTheme.titleSmall),
                              Text(
                                b.specialty,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: b.isActive,
                          onChanged: (_) => store.toggleBarberActive(b.id),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        StatusPill(
                          label: 'العمولة: ${b.commissionPercent}%',
                          color: AppColors.gold,
                          compact: true,
                        ),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: b.isActive ? 'نشط' : 'موقوف',
                          color: b.isActive ? AppColors.success : AppColors.error,
                          compact: true,
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'تقليل العمولة',
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: b.commissionPercent <= 20
                              ? null
                              : () => store.updateBarberCommission(
                                    b.id,
                                    b.commissionPercent - 5,
                                  ),
                        ),
                        IconButton(
                          tooltip: 'زيادة العمولة',
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: b.commissionPercent >= 70
                              ? null
                              : () => store.updateBarberCommission(
                                    b.id,
                                    b.commissionPercent + 5,
                                  ),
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
        onPressed: () => _invite(context, store),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('دعوة حلاق'),
      ),
    );
  }
}
