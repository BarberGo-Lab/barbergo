import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class AdminComplaintsScreen extends StatelessWidget {
  const AdminComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<ComplaintTicket> items = store.complaints;

    return Scaffold(
      appBar: AppBar(title: const Text('مراجعة الشكاوى')),
      body: StateViewWrapper(
        isEmpty: items.isEmpty,
        emptyTitle: 'لا توجد شكاوى حالياً',
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, int i) {
            final ComplaintTicket c = items[i];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(c.subject,
                              style: Theme.of(context).textTheme.titleSmall),
                        ),
                        StatusPill(
                          label: c.status.labelAr,
                          color: c.status.color,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${c.customerName} ضد ${c.salonName} • ${AppFormatters.relativeTime(c.createdAt)}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(c.message, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: ComplaintStatus.values.map((st) {
                        return ChoiceChip(
                          label: Text(st.labelAr),
                          selected: c.status == st,
                          onSelected: (_) {
                            store.updateComplaintStatus(
                              c.id,
                              st,
                              resolutionNote: st == ComplaintStatus.resolved
                                  ? 'تمت المعالجة والإغلاق من إدارة المنصة.'
                                  : c.resolutionNote,
                            );
                            showAppSnackBar(
                              context,
                              'تم تحديث حالة الشكوى إلى: ${st.labelAr}.',
                            );
                          },
                        );
                      }).toList(),
                    ),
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
