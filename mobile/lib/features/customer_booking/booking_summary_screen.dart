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

class BookingSummaryScreen extends StatefulWidget {
  const BookingSummaryScreen({super.key});

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  final TextEditingController _couponCtrl = TextEditingController();

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  void _applyCoupon(MockAppStore store) {
    final String? err = store.applyCoupon(_couponCtrl.text);
    if (err != null) {
      showAppSnackBar(context, err, isError: true);
    } else {
      showAppSnackBar(context, 'تم تطبيق كوبون الخصم بنجاح!', isSuccess: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final BookingDraft draft = store.draft;
    final Salon salon =
        store.salonById(draft.salonId) ?? store.searchableSalons.first;
    final Barber? barber = store.barberById(draft.barberId);
    final CatalogStyle? style = store.styleById(draft.catalogStyleId);
    final DateTime start =
        draft.selectedStartTime ?? DateTime.now().add(const Duration(hours: 2));
    final bool holdExpired =
        draft.holdExpiresAt != null && store.draftHoldRemainingSeconds <= 0;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('ملخص الحجز')),
      body: Column(
        children: <Widget>[
          const BookingStepIndicator(
            currentStep: 6,
            label: 'راجع تفاصيل حجزك وأضف كوبون الخصم قبل الدفع',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              children: <Widget>[
                const BookingHoldBanner(),
                if (draft.holdExpiresAt != null && !holdExpired)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: store.expireDraftHold,
                      child: const Text('محاكاة انتهاء مهلة القفل (للاختبار)'),
                    ),
                  ),
                if (store.isCustomerRestrictedByNoShow)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.warning_rounded, color: AppColors.error),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'لديك ${store.customer.noShowCount} حالات عدم حضور — الحجز الفوري مقيّد.',
                            style: const TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(salon.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(salon.address, style: theme.textTheme.bodySmall),
                        const Divider(height: 22),
                        _RowItem(
                          'الحلاق',
                          barber?.name ?? 'أقرب حلاق متاح (Fastest Slot)',
                        ),
                        _RowItem('نوع الخدمة', draft.serviceType.labelAr),
                        _RowItem(
                          'التاريخ والوقت',
                          '${AppFormatters.shortDate(start)} • ${AppFormatters.time12(start)}',
                        ),
                        _RowItem(
                          'المدة الإجمالية',
                          AppFormatters.duration(store.draftDurationMin),
                        ),
                        _RowItem(
                          'الخدمات',
                          servicesSummaryFor(store, draft.serviceIds),
                        ),
                        if (style != null)
                          _RowItem('القصة المختارة', style.title),
                        if (draft.referenceImageLabel != null)
                          _RowItem('صورة مرجعية', draft.referenceImageLabel!),
                        if (draft.notes.trim().isNotEmpty)
                          _RowItem('ملاحظات للحلاق', draft.notes.trim()),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('كوبون الخصم', style: theme.textTheme.titleSmall),
                        const SizedBox(height: 8),
                        if (draft.couponCode != null)
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.success,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'تم تطبيق ${draft.couponCode} (خصم ${AppFormatters.price(store.draftDiscount)})',
                                  style: const TextStyle(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: store.removeCoupon,
                                child: const Text('إزالة'),
                              ),
                            ],
                          )
                        else ...<Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: AppTextField(
                                  controller: _couponCtrl,
                                  hint: 'أدخل الكود (مثال: BARBER20)',
                                  textDirection: TextDirection.ltr,
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: () => _applyCoupon(store),
                                child: const Text('تطبيق'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            children: <Widget>[
                              ActionChip(
                                label: const Text('جرّب BARBER20'),
                                onPressed: () {
                                  _couponCtrl.text = AppConfig.demoPercentCoupon;
                                  _applyCoupon(store);
                                },
                              ),
                              ActionChip(
                                label: const Text('جرّب CAIRO50'),
                                onPressed: () {
                                  _couponCtrl.text = AppConfig.demoFixedCoupon;
                                  _applyCoupon(store);
                                },
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: <Widget>[
                        _PriceRow('مجموع الخدمات',
                            AppFormatters.price(store.draftServicesSubtotal)),
                        if (store.draftHomeFee > 0)
                          _PriceRow('رسوم الخدمة المنزلية',
                              AppFormatters.price(store.draftHomeFee)),
                        if (store.draftDiscount > 0)
                          _PriceRow(
                            'الخصم (${draft.couponCode})',
                            '- ${AppFormatters.price(store.draftDiscount)}',
                            color: AppColors.success,
                          ),
                        const Divider(height: 20),
                        _PriceRow(
                          'الإجمالي النهائي',
                          AppFormatters.price(store.draftTotal),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'سياسة الإلغاء: إلغاء مجاني حتى ${AppConfig.freeCancelHoursBefore} ساعة قبل الموعد.',
                  style: theme.textTheme.labelSmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PrimaryButton(
            label: holdExpired ? 'اختر موعداً جديداً' : 'المتابعة إلى الدفع',
            goldAccent: true,
            onPressed: () {
              if (store.isCustomerRestrictedByNoShow) {
                Navigator.of(context).pushNamed(AppRoutes.noShowRestricted);
                return;
              }
              if (holdExpired) {
                Navigator.of(context)
                    .pushReplacementNamed(AppRoutes.selectDateTime);
                return;
              }
              Navigator.of(context).pushNamed(AppRoutes.paymentMethod);
            },
          ),
        ),
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 108,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.titleSmall),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(this.label, this.value, {this.bold = false, this.color});
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(label,
                style: bold
                    ? theme.textTheme.titleMedium
                    : theme.textTheme.bodyMedium),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: (bold ? theme.textTheme.titleMedium : theme.textTheme.titleSmall)
                ?.copyWith(color: color ?? (bold ? theme.colorScheme.primary : null)),
          ),
        ],
      ),
    );
  }
}
