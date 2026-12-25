import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class AdminSalonApprovalsScreen extends StatelessWidget {
  const AdminSalonApprovalsScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Salon> sorted = List<Salon>.from(store.allSalons)
      ..sort((Salon a, Salon b) =>
          a.approvalStatus.index.compareTo(b.approvalStatus.index));

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !embedded,
        title: const Text('اعتماد الصالونات'),
      ),
      body: StateViewWrapper(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: sorted.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, int i) {
            final Salon s = sorted[i];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(s.name,
                              style: Theme.of(context).textTheme.titleSmall),
                        ),
                        StatusPill(
                          label: s.approvalStatus.labelAr,
                          color: s.approvalStatus.color,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${s.district} • ${s.address}',
                        style: Theme.of(context).textTheme.bodySmall),
                    Text('المستندات: ${s.galleryTitles.join('، ')}',
                        style: Theme.of(context).textTheme.labelSmall),
                    if (s.approvalStatus == ApprovalStatus.pending) ...<Widget>[
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: PrimaryButton(
                              label: 'اعتماد وتفعيل',
                              goldAccent: true,
                              onPressed: () {
                                store.setSalonApproval(
                                    s.id, ApprovalStatus.approved);
                                showAppSnackBar(
                                  context,
                                  'تم اعتماد "${s.name}" وظهر في بحث العميل.',
                                  isSuccess: true,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SecondaryButton(
                              label: 'رفض',
                              color: AppColors.error,
                              onPressed: () => store.setSalonApproval(
                                s.id,
                                ApprovalStatus.rejected,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
