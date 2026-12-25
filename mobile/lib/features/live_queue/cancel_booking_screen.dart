import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class CancelBookingScreen extends StatefulWidget {
  const CancelBookingScreen({super.key, this.bookingId});
  final String? bookingId;

  @override
  State<CancelBookingScreen> createState() => _CancelBookingScreenState();
}

class _CancelBookingScreenState extends State<CancelBookingScreen> {
  String _reason = 'تغيير في مواعيد العمل أو الظروف الشخصية';
  final TextEditingController _noteCtrl = TextEditingController();

  static const List<String> _reasons = <String>[
    'تغيير في مواعيد العمل أو الظروف الشخصية',
    'حجزت موعداً آخر عن طريق الخطأ',
    'وقت الانتظار أو التأخير أطول من المتوقع',
    'تغيير الحلاق أو الصالون',
    'سبب آخر',
  ];

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Booking booking = store.bookingById(widget.bookingId) ??
        store.activeCustomerBooking ??
        store.customerBookings.first;
    final int hoursLeft = booking.startTime.difference(DateTime.now()).inHours;
    final bool isFree = hoursLeft >= AppConfig.freeCancelHoursBefore;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('إلغاء الحجز')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: (isFree ? AppColors.success : AppColors.warning)
                  .withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (isFree ? AppColors.success : AppColors.warning)
                    .withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  isFree
                      ? Icons.verified_outlined
                      : Icons.warning_amber_rounded,
                  color: isFree ? AppColors.success : AppColors.warning,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isFree
                        ? 'الإلغاء مجاني لأن الموعد بعد أكثر من ${AppConfig.freeCancelHoursBefore} ساعة. سيتم تحرير الفترة فوراً.'
                        : 'الموعد خلال أقل من ${AppConfig.freeCancelHoursBefore} ساعة! الإلغاء المتأخر قد يخصم العربون وفق سياسة الصالون.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isFree ? AppColors.success : AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('اختر سبب إلغاء الحجز #${booking.code}',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final String r in _reasons)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SelectableOptionCard(
                title: r,
                selected: _reason == r,
                onTap: () => setState(() => _reason = r),
              ),
            ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _noteCtrl,
            label: 'ملاحظات إضافية (اختياري)',
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final String fullReason = _noteCtrl.text.trim().isEmpty
                  ? _reason
                  : '$_reason — ${_noteCtrl.text.trim()}';
              store.updateBookingStatus(
                booking.id,
                BookingStatus.cancelled,
                reason: fullReason,
              );
              showAppSnackBar(
                context,
                'تم إلغاء الحجز وتحرير الفترة الزمنية.',
                isSuccess: true,
              );
              if (Navigator.canPop(context)) Navigator.pop(context);
            },
            child: const Text('تأكيد إلغاء الحجز'),
          ),
        ],
      ),
    );
  }
}
