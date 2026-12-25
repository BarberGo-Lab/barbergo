import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class SelectServiceTypeScreen extends StatelessWidget {
  const SelectServiceTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final BookingDraft draft = store.draft;
    final Salon? salon = store.salonById(draft.salonId);
    final bool homeSupported = salon?.supportsHomeService ?? true;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('مكان تنفيذ الخدمة')),
      body: Column(
        children: <Widget>[
          const BookingStepIndicator(
            currentStep: 3,
            label: 'اختر الحلاقة داخل الصالون أو الخدمة المنزلية',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              children: <Widget>[
                SelectableOptionCard(
                  title: 'داخل الصالون',
                  subtitle:
                      'مجاناً دون رسوم انتقال • متابعة فورية للطابور الحي وتذكرة QR.',
                  selected: draft.serviceType == ServiceType.inSalon,
                  leading: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.store_mall_directory_outlined,
                      color: AppColors.gold,
                    ),
                  ),
                  trailing: const Text(
                    '0 ج.م',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  onTap: () => store.updateDraft(
                    draft.copyWith(serviceType: ServiceType.inSalon),
                  ),
                ),
                const SizedBox(height: 12),
                SelectableOptionCard(
                  title: 'خدمة منزلية (حتى باب البيت)',
                  subtitle: homeSupported
                      ? 'يصلك الحلاق بأدواته المعقّمة مع تتبع لحظي على الخريطة.'
                      : 'هذا الصالون لا يوفّر الخدمة المنزلية حالياً.',
                  enabled: homeSupported,
                  selected: draft.serviceType == ServiceType.homeService,
                  leading: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.statusOnTheWay.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.home_work_outlined,
                      color: AppColors.statusOnTheWay,
                    ),
                  ),
                  trailing: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      const PhaseTwoBadge(),
                      const SizedBox(height: 4),
                      Text(
                        '+${AppFormatters.price(AppConfig.homeServiceFee)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  onTap: () => store.updateDraft(
                    draft.copyWith(serviceType: ServiceType.homeService),
                  ),
                ),
                if (draft.serviceType == ServiceType.homeService) ...<Widget>[
                  const SizedBox(height: 20),
                  SectionHeader(
                    title: 'اختر عنوان الزيارة',
                    actionLabel: 'إدارة العناوين',
                    onAction: () =>
                        Navigator.of(context).pushNamed(AppRoutes.savedAddresses),
                  ),
                  const SizedBox(height: 10),
                  for (final SavedAddress addr in store.addresses)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SelectableOptionCard(
                        title: '${addr.label} — ${addr.district}',
                        subtitle: addr.formattedAddress,
                        selected: (draft.selectedAddressId ?? store.defaultAddress.id) ==
                            addr.id,
                        leading: const Icon(Icons.location_on_outlined),
                        onTap: () => store.updateDraft(
                          draft.copyWith(selectedAddressId: addr.id),
                        ),
                      ),
                    ),
                ] else if (salon != null) ...<Widget>[
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.gold,
                      ),
                      title: Text(salon.name, style: theme.textTheme.titleSmall),
                      subtitle: Text(salon.address),
                    ),
                  ),
                ],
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
            label: 'التالي: التاريخ والموعد',
            goldAccent: true,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.selectDateTime),
          ),
        ),
      ),
    );
  }
}
