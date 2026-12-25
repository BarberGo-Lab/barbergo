import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../state/app_store_scope.dart';
import '../theme/app_colors.dart';
import 'formatters.dart';

String servicesSummaryFor(MockAppStore store, List<String> serviceIds) {
  final List<String> names = serviceIds
      .map((String id) => store.serviceById(id)?.name)
      .whereType<String>()
      .toList();
  if (names.isEmpty) return 'خدمة حلاقة';
  return names.join(' + ');
}

/// شريط عدّ تنازلي حي لقفل الموعد المؤقت (HOLD — 5 دقائق).
class BookingHoldBanner extends StatefulWidget {
  const BookingHoldBanner({super.key, this.onExpired});
  final VoidCallback? onExpired;

  @override
  State<BookingHoldBanner> createState() => _BookingHoldBannerState();
}

class _BookingHoldBannerState extends State<BookingHoldBanner> {
  Timer? _timer;
  bool _notifiedExpired = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final int rem = AppStoreScope.read(context).draftHoldRemainingSeconds;
      if (rem <= 0 && !_notifiedExpired) {
        _notifiedExpired = true;
        widget.onExpired?.call();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    if (store.draft.holdExpiresAt == null) return const SizedBox.shrink();
    final int rem = store.draftHoldRemainingSeconds;
    final bool expired = rem <= 0;
    final Color color = expired ? AppColors.error : AppColors.warning;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            expired ? Icons.timer_off_outlined : Icons.lock_clock_rounded,
            size: 19,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              expired
                  ? 'انتهت مهلة قفل الموعد المؤقت (HOLD). اختر موعداً جديداً.'
                  : 'الموعد محجوز مؤقتاً لك (HOLD) — أتمم الطلب خلال ${AppFormatters.countdown(rem)}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// مؤشر خطوات مسار إنشاء الحجز في أعلى الشاشة.
class BookingStepIndicator extends StatelessWidget {
  const BookingStepIndicator({
    super.key,
    required this.currentStep,
    this.totalSteps = 7,
    required this.label,
  });

  final int currentStep;
  final int totalSteps;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(label, style: theme.textTheme.labelMedium),
              ),
              Text(
                'الخطوة $currentStep من $totalSteps',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: currentStep / totalSteps,
              minHeight: 6,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
            ),
          ),
        ],
      ),
    );
  }
}

/// شريط تقدم حالة الحجز الحي (Stepper) يدعم الصالون والخدمة المنزلية.
class BookingProgressStepper extends StatelessWidget {
  const BookingProgressStepper({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    if (booking.status == BookingStatus.cancelled ||
        booking.status == BookingStatus.noShow) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: booking.status.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: booking.status.color.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: <Widget>[
            Icon(booking.status.icon, color: booking.status.color),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    booking.status == BookingStatus.cancelled
                        ? 'تم إلغاء هذا الحجز وتحرير الفترة الزمنية'
                        : 'تم تسجيل عدم حضور العميل (No-Show)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: booking.status.color,
                    ),
                  ),
                  if (booking.cancelReason != null)
                    Text(
                      'السبب: ${booking.cancelReason}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final List<BookingStatus> steps = booking.serviceType == ServiceType.homeService
        ? const <BookingStatus>[
            BookingStatus.pending,
            BookingStatus.confirmed,
            BookingStatus.onTheWay,
            BookingStatus.checkedIn,
            BookingStatus.inProgress,
            BookingStatus.completed,
          ]
        : const <BookingStatus>[
            BookingStatus.pending,
            BookingStatus.confirmed,
            BookingStatus.checkedIn,
            BookingStatus.inProgress,
            BookingStatus.completed,
          ];

    final int activeIdx = steps.indexOf(booking.status).clamp(0, steps.length - 1);
    final ThemeData theme = Theme.of(context);

    return Column(
      children: List<Widget>.generate(steps.length, (int i) {
        final BookingStatus st = steps[i];
        final bool done = i < activeIdx;
        final bool current = i == activeIdx;
        final Color dotColor = (done || current)
            ? (current ? AppColors.gold : AppColors.success)
            : theme.colorScheme.outline;
        final bool isLast = i == steps.length - 1;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 28,
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (done || current)
                            ? dotColor
                            : theme.colorScheme.surface,
                        border: Border.all(color: dotColor, width: 2),
                      ),
                      child: Icon(
                        done ? Icons.check_rounded : st.icon,
                        size: 13,
                        color: (done || current)
                            ? (current ? AppColors.charcoal : Colors.white)
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: done ? AppColors.success : theme.colorScheme.outline,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        st.labelAr,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: current
                              ? theme.colorScheme.primary
                              : (done
                                  ? theme.colorScheme.onSurface
                                  : theme.colorScheme.onSurfaceVariant),
                        ),
                      ),
                      Text(
                        _stepDescription(st, booking.serviceType),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  String _stepDescription(BookingStatus st, ServiceType type) {
    switch (st) {
      case BookingStatus.pending:
        return 'تم إرسال الطلب وملف القصة (Style Brief) للصالون.';
      case BookingStatus.confirmed:
        return 'تم تثبيت الموعد وجدولة التذكير قبل 30 دقيقة.';
      case BookingStatus.onTheWay:
        return 'الحلاق في طريقه إلى عنوانك المحفوظ.';
      case BookingStatus.checkedIn:
        return type == ServiceType.homeService
            ? 'وصل الحلاق وجاهز لبدء الخدمة.'
            : 'تم تسجيل الوصول ودخولك في الطابور الحي.';
      case BookingStatus.inProgress:
        return 'الخدمة قيد التنفيذ حالياً.';
      case BookingStatus.completed:
        return 'تمت الخدمة بنجاح — يمكنك الآن إضافة تقييم موثق.';
      case BookingStatus.hold:
      case BookingStatus.cancelled:
      case BookingStatus.noShow:
        return '';
    }
  }
}
