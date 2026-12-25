import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class OwnerReviewsComplaintsScreen extends StatelessWidget {
  const OwnerReviewsComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Review> reviews = store.reviewsForSalon(store.ownerSalon.id);
    final List<ComplaintTicket> complaints = store.complaints;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقييمات والشكاوى'),
          bottom: TabBar(
            tabs: <Tab>[
              Tab(text: 'التقييمات (${reviews.length})'),
              Tab(text: 'الشكاوى (${complaints.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: reviews.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, int i) {
                final Review r = reviews[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(r.customerName,
                                  style: Theme.of(context).textTheme.titleSmall),
                            ),
                            Text(
                              'صالون ${r.salonRating}★ • حلاق ${r.barberRating}★',
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(r.comment),
                        if (r.ownerReply != null) ...<Widget>[
                          const SizedBox(height: 6),
                          Text(
                            'ردك: ${r.ownerReply}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: () {
                              store.replyToReview(
                                r.id,
                                'شكراً لتقييمك يا أستاذ ${r.customerName}، نورت جنتلمان لاونج!',
                              );
                              showAppSnackBar(
                                  context, 'تم إرسال الرد على التقييم.',
                                  isSuccess: true);
                            },
                            child: const Text('رد سريع'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: complaints.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, int i) {
                final ComplaintTicket c = complaints[i];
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
                        Text('${c.customerName} • ${c.message}',
                            style: Theme.of(context).textTheme.bodySmall),
                        if (c.status != ComplaintStatus.resolved) ...<Widget>[
                          const SizedBox(height: 10),
                          SecondaryButton(
                            label: 'تحديد كتم الحل',
                            onPressed: () => store.updateComplaintStatus(
                              c.id,
                              ComplaintStatus.resolved,
                              resolutionNote: 'تم التواصل مع العميل وحل المشكلة.',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
