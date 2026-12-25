import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class WalletPaymentsScreen extends StatelessWidget {
  const WalletPaymentsScreen({super.key});

  Future<void> _topUp(BuildContext context, MockAppStore store) async {
    int amount = 200;
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setLocal) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('شحن المحفظة (محاكاة)',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <int>[100, 200, 300, 500, 1000]
                      .map((int v) => ChoiceChip(
                            label: Text('$v ج.م'),
                            selected: amount == v,
                            onSelected: (_) => setLocal(() => amount = v),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'شحن $amount ج.م الآن',
                  goldAccent: true,
                  onPressed: () {
                    store.topUpWallet(amount);
                    Navigator.pop(ctx);
                    showAppSnackBar(
                      context,
                      'تمت إضافة $amount ج.م إلى محفظتك.',
                      isSuccess: true,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _addCard(BuildContext context, MockAppStore store) async {
    final TextEditingController last4Ctrl = TextEditingController(text: '9042');
    String brand = 'Mastercard';
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setLocal) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('إضافة بطاقة بنكية (محاكاة)',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: <String>['Visa', 'Mastercard', 'Meeza']
                      .map((String b) => ChoiceChip(
                            label: Text(b),
                            selected: brand == b,
                            onSelected: (_) => setLocal(() => brand = b),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: last4Ctrl,
                  label: 'آخر 4 أرقام للبطاقة',
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'حفظ البطاقة',
                  onPressed: () {
                    final String digits = last4Ctrl.text.trim();
                    store.addPaymentCard(
                      SavedPaymentCard(
                        id: 'card_${DateTime.now().millisecondsSinceEpoch}',
                        brand: brand,
                        last4: digits.length >= 4
                            ? digits.substring(digits.length - 4)
                            : '1234',
                        holderName: store.customer.name.toUpperCase(),
                        expiry: '12/29',
                      ),
                    );
                    Navigator.pop(ctx);
                    showAppSnackBar(
                      context,
                      'تمت إضافة بطاقة $brand بنجاح.',
                      isSuccess: true,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('المحفظة وطرق الدفع')),
      body: StateViewWrapper(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[AppColors.charcoal, Color(0xFF3A2E1E)],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.7),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'رصيد محفظة BarberGo',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppFormatters.price(store.customer.walletBalance),
                    style: const TextStyle(
                      color: AppColors.goldLight,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'شحن الرصيد (محاكاة)',
                    icon: Icons.add_rounded,
                    goldAccent: true,
                    onPressed: () => _topUp(context, store),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: 'البطاقات المحفوظة',
              actionLabel: 'إضافة بطاقة',
              onAction: () => _addCard(context, store),
            ),
            const SizedBox(height: 8),
            for (final SavedPaymentCard card in store.paymentCards)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.credit_card_rounded,
                        color: AppColors.gold),
                    title: Text('${card.brand} •••• ${card.last4}'),
                    subtitle: Text('تنتهي في ${card.expiry}'),
                    trailing: card.isDefault
                        ? const StatusPill(
                            label: 'افتراضية',
                            color: AppColors.success,
                            compact: true,
                          )
                        : null,
                  ),
                ),
              ),
            const SizedBox(height: 18),
            const SectionHeader(title: 'سجل العمليات'),
            const SizedBox(height: 8),
            for (final WalletTransaction tx in store.walletTransactions)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (tx.isCredit
                              ? AppColors.success
                              : AppColors.error)
                          .withValues(alpha: 0.14),
                      child: Icon(
                        tx.isCredit
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        color: tx.isCredit ? AppColors.success : AppColors.error,
                        size: 18,
                      ),
                    ),
                    title: Text(tx.title, style: theme.textTheme.titleSmall),
                    subtitle: Text(
                      '${tx.subtitle} • ${AppFormatters.shortDate(tx.date)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    trailing: Text(
                      '${tx.isCredit ? '+' : '-'}${tx.amount} ج.م',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: tx.isCredit ? AppColors.success : AppColors.error,
                      ),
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
