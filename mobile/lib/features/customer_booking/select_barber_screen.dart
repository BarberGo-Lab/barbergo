import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class SelectBarberScreen extends StatelessWidget {
  const SelectBarberScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final String salonId = store.draft.salonId ?? store.searchableSalons.first.id;
    final List<Barber> barbers = store.barbersForSalon(salonId);
    final BookingDraft draft = store.draft;

    return Scaffold(
      appBar: AppBar(title: const Text('اختر الحلاق')),
      body: Column(
        children: <Widget>[
          const BookingStepIndicator(
            currentStep: 2,
            label: 'حدد حلاقك المفضل أو أقرب موعد متاح (Fastest Slot)',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              children: <Widget>[
                SelectableOptionCard(
                  title: 'أقرب حلاق متاح (Fastest Slot)',
                  subtitle:
                      'يختار النظام تلقائياً أول حلاق متاح يتناسب مع مدة خدماتك.',
                  selected: draft.isFastestSlot && draft.barberId == null,
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.bolt_rounded, color: AppColors.gold),
                  ),
                  onTap: () => store.updateDraft(
                    draft.copyWith(clearBarber: true, isFastestSlot: true),
                  ),
                ),
                const SizedBox(height: 14),
                for (final Barber b in barbers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BarberCard(
                      barber: b,
                      selected: draft.barberId == b.id,
                      onTap: () => store.updateDraft(
                        draft.copyWith(barberId: b.id, isFastestSlot: false),
                      ),
                      trailing: Icon(
                        draft.barberId == b.id
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: draft.barberId == b.id ? AppColors.gold : null,
                      ),
                    ),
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
            label: 'التالي: نوع الخدمة',
            goldAccent: true,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.selectServiceType),
          ),
        ),
      ),
    );
  }
}
