import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  bool _processing = false;

  Future<void> _confirmAndPay(MockAppStore store) async {
    setState(() => _processing = true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Dialog(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
                ),
                SizedBox(height: 16),
                Text(
                  'جارٍ تنفيذ الحجز الذري ومعالجة الدفع...',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 6),
                Text(
                  'التحقق من عدم تعارض الموعد (Zero Double-Booking)',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    Navigator.of(context).pop(); // إغلاق نافذة المعالجة
    final Booking created = store.createBookingFromDraft();
    setState(() => _processing = false);
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.bookingConfirmation,
      ModalRoute.withName(AppRoutes.customerShell),
      arguments: created.id,
    );
  }

  void _simulateConflict() {
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        icon: const Icon(Icons.event_busy_rounded, color: AppColors.error, size: 36),
        title: const Text('تم حجز الموعد للتو!'),
        content: const Text(
          'محاكاة Atomic Transaction: قام عميل آخر بتأكيد نفس الفترة الزمنية قبل ثوانٍ. يرجى اختيار موعد بديل.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushReplacementNamed(AppRoutes.selectDateTime);
            },
            child: const Text('اختيار موعد آخر'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final PaymentMethod selected = store.draft.paymentMethod;
    final int total = store.draftTotal;
    final int deposit = (total * AppConfig.mockDepositRatio).round();
    final ThemeData theme = Theme.of(context);

    String subtitleFor(PaymentMethod m) {
      switch (m) {
        case PaymentMethod.cash:
          return 'ادفع المبلغ كاملاً عند الوصول للصالون.';
        case PaymentMethod.card:
          return 'Visa •••• 4829 (محاكاة آمنة بدون خصم حقيقي).';
        case PaymentMethod.wallet:
          return 'رصيد محفظتك الحالي: ${AppFormatters.price(store.customer.walletBalance)}.';
        case PaymentMethod.deposit:
          return 'ادفع الآن ${AppFormatters.price(deposit)} والباقي في الصالون.';
      }
    }

    final int payableNow = selected == PaymentMethod.cash
        ? 0
        : (selected == PaymentMethod.deposit ? deposit : total);

    return Scaffold(
      appBar: AppBar(title: const Text('وسيلة الدفع')),
      body: Column(
        children: <Widget>[
          const BookingStepIndicator(
            currentStep: 7,
            label: 'اختر طريقة الدفع المناسبة (محاكاة محلية)',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              children: <Widget>[
                const BookingHoldBanner(),
                const SizedBox(height: 16),
                for (final PaymentMethod m in PaymentMethod.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SelectableOptionCard(
                      title: m.labelAr,
                      subtitle: subtitleFor(m),
                      selected: selected == m,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(m.icon, color: AppColors.gold),
                      ),
                      onTap: () => store.updateDraft(
                        store.draft.copyWith(paymentMethod: m),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: _simulateConflict,
                  icon: const Icon(Icons.bug_report_outlined, size: 18),
                  label: const Text('محاكاة تعارض موعد (Double-Booking)'),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(top: BorderSide(color: theme.colorScheme.outline)),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      payableNow == 0 ? 'الدفع عند الوصول' : 'المطلوب الآن',
                      style: theme.textTheme.labelSmall,
                    ),
                    Text(
                      AppFormatters.price(payableNow == 0 ? total : payableNow),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              PrimaryButton(
                label: 'تأكيد الحجز الآن',
                expand: false,
                goldAccent: true,
                isLoading: _processing,
                onPressed: () => _confirmAndPay(store),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
