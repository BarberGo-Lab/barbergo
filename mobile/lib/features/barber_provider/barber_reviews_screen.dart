import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class BarberReviewsScreen extends StatelessWidget {
  const BarberReviewsScreen({super.key});

  Future<void> _reply(
    BuildContext context,
    MockAppStore store,
    Review review,
  ) async {
    final TextEditingController ctrl =
        TextEditingController(text: review.ownerReply ?? '');
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text('الرد على ${review.customerName}'),
        content: AppTextField(
          controller: ctrl,
          hint: 'اكتب رداً لطيفاً...',
          maxLines: 3,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                store.replyToReview(review.id, ctrl.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: const Text('نشر الرد'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Barber barber = store.activeBarber;
    final List<Review> reviews = store.reviewsForBarber(barber.id);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('تقييماتي الموثّقة')),
      body: StateViewWrapper(
        isEmpty: reviews.isEmpty,
        emptyIcon: Icons.star_border_rounded,
        emptyTitle: 'لا توجد تقييمات بعد',
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: <Widget>[
                    Text(
                      AppFormatters.rating(barber.avgRating),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: AppColors.gold,
                      ),
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(Icons.star_rounded, color: AppColors.gold),
                        Icon(Icons.star_rounded, color: AppColors.gold),
                        Icon(Icons.star_rounded, color: AppColors.gold),
                        Icon(Icons.star_rounded, color: AppColors.gold),
                        Icon(Icons.star_half_rounded, color: AppColors.gold),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('بناءً على ${barber.reviewsCount} تقييم موثّق',
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            for (final Review r in reviews)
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
                              child: Text(r.customerName,
                                  style: theme.textTheme.titleSmall),
                            ),
                            Text(
                              '${r.barberRating}/5 ★',
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(r.comment, style: theme.textTheme.bodyMedium),
                        if (r.ownerReply != null) ...<Widget>[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('ردك: ${r.ownerReply}',
                                style: theme.textTheme.bodySmall),
                          ),
                        ],
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: () => _reply(context, store, r),
                            child: Text(
                              r.ownerReply == null ? 'الرد على العميل' : 'تعديل الرد',
                            ),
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
    );
  }
}
