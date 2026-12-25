import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

/// التقييم الموثق المزدوج: يقتصر على الحجوزات المكتملة، مرة واحدة، مع فصل تقييم الصالون عن الحلاق.
class ReviewBookingScreen extends StatefulWidget {
  const ReviewBookingScreen({super.key, this.bookingId});
  final String? bookingId;

  @override
  State<ReviewBookingScreen> createState() => _ReviewBookingScreenState();
}

class _ReviewBookingScreenState extends State<ReviewBookingScreen> {
  int _salonRating = 5;
  int _barberRating = 5;
  final Set<String> _tags = <String>{'دقة في الموعد', 'مطابق للصورة'};
  final TextEditingController _commentCtrl = TextEditingController();

  static const List<String> _quickTags = <String>[
    'دقة في الموعد',
    'نظافة عالية',
    'مطابق للصورة',
    'معاملة راقية',
    'قيمة مقابل سعر',
    'انتظار قصير',
  ];

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Booking booking = store.bookingById(widget.bookingId) ??
        store.lastCompletedCustomerBooking ??
        store.customerBookings.first;
    final Salon? salon = store.salonById(booking.salonId);
    final Barber? barber = store.barberById(booking.barberId);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('تقييم الزيارة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          const StatusPill(
            label:
                'تقييم موثّق • متاح مرة واحدة خلال ${AppConfig.reviewWindowDays} أيام',
            color: AppColors.success,
            icon: Icons.verified_rounded,
          ),
          const SizedBox(height: 16),
          if (booking.isReviewed)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: <Widget>[
                    const Icon(Icons.task_alt_rounded,
                        size: 48, color: AppColors.success),
                    const SizedBox(height: 10),
                    Text('تم تقييم هذا الحجز مسبقاً',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'وفق قاعدة المنصة، يسمح بتقييم واحد موثّق لكل حجز مكتمل.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            )
          else ...<Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    Text('1. تقييم الصالون (النظافة والمكان)',
                        style: theme.textTheme.titleSmall),
                    Text(salon?.name ?? '', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    _StarRow(
                      value: _salonRating,
                      onChanged: (int v) => setState(() => _salonRating = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    Text('2. تقييم الحلاق (الدقة والالتزام)',
                        style: theme.textTheme.titleSmall),
                    Text(barber?.name ?? '', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    _StarRow(
                      value: _barberRating,
                      onChanged: (int v) => setState(() => _barberRating = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('ما أكثر ما أعجبك؟', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickTags.map((String t) {
                return FilterChip(
                  label: Text(t),
                  selected: _tags.contains(t),
                  onSelected: (bool v) => setState(() {
                    if (v) {
                      _tags.add(t);
                    } else {
                      _tags.remove(t);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _commentCtrl,
              label: 'اكتب تعليقك',
              hint: 'كيف كانت جودة القصة ومدى تطابقها مع ملاحظاتك؟',
              maxLines: 4,
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'إرسال التقييم الموثّق',
              goldAccent: true,
              onPressed: () {
                final String? err = store.submitReview(
                  bookingId: booking.id,
                  salonRating: _salonRating,
                  barberRating: _barberRating,
                  comment: _commentCtrl.text,
                  tags: _tags.toList(),
                );
                if (err != null) {
                  showAppSnackBar(context, err, isError: true);
                } else {
                  showAppSnackBar(
                    context,
                    'شكراً لك! تم نشر تقييمك الموثّق للصالون والحلاق.',
                    isSuccess: true,
                  );
                  if (Navigator.canPop(context)) Navigator.pop(context);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(5, (int i) {
        final int star = i + 1;
        return IconButton(
          onPressed: () => onChanged(star),
          icon: Icon(
            star <= value ? Icons.star_rounded : Icons.star_border_rounded,
            size: 34,
            color: AppColors.gold,
          ),
        );
      }),
    );
  }
}
