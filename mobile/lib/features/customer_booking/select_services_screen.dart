import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class SelectServicesScreen extends StatelessWidget {
  const SelectServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final String salonId = store.draft.salonId ?? store.searchableSalons.first.id;
    final Salon? salon = store.salonById(salonId);
    final List<BarberService> services = store.servicesForSalon(salonId);
    final ThemeData theme = Theme.of(context);
    final int count = store.draft.serviceIds.length;

    return Scaffold(
      appBar: AppBar(title: const Text('اختر الخدمات')),
      body: Column(
        children: <Widget>[
          BookingStepIndicator(
            currentStep: 1,
            label: salon?.name ?? 'الصالون المختار',
          ),
          Expanded(
            child: StateViewWrapper(
              isEmpty: services.isEmpty,
              emptyTitle: 'لا توجد خدمات متاحة',
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: services.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, int i) {
                  final BarberService srv = services[i];
                  return ServiceCard(
                    service: srv,
                    selected: store.draft.serviceIds.contains(srv.id),
                    onTap: () => store.toggleDraftService(srv.id),
                  );
                },
              ),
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
                      count == 0
                          ? 'لم تختر أي خدمة بعد'
                          : '$count خدمة • ${AppFormatters.duration(store.draftDurationMin)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                    Text(
                      AppFormatters.price(store.draftServicesSubtotal),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              PrimaryButton(
                label: 'التالي: الحلاق',
                expand: false,
                goldAccent: true,
                onPressed: count == 0
                    ? null
                    : () => Navigator.of(context).pushNamed(AppRoutes.selectBarber),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
