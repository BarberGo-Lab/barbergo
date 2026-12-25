import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class BarberWorkingHoursScreen extends StatelessWidget {
  const BarberWorkingHoursScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Barber barber = store.activeBarber;
    final ThemeData theme = Theme.of(context);

    void toggleDay(int index, bool working) {
      final List<BarberDaySchedule> next =
          List<BarberDaySchedule>.from(barber.schedule);
      next[index] = next[index].copyWith(isWorking: working);
      store.updateBarberSchedule(barber.id, next);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('مواعيد العمل والاستراحات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: <Widget>[
          Text(
            'جدولك مستقل عن ساعات عمل الصالون العامة ويُستخدم مباشرة في محرك المواعيد الديناميكي.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < barber.schedule.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(barber.schedule[i].dayName,
                                style: theme.textTheme.titleSmall),
                            Text(
                              barber.schedule[i].isWorking
                                  ? 'دوام: ${barber.schedule[i].startHour} - ${barber.schedule[i].endHour} • راحة: ${barber.schedule[i].breakStart} - ${barber.schedule[i].breakEnd}'
                                  : 'إجازة أسبوعية',
                              style: TextStyle(
                                fontSize: 12,
                                color: barber.schedule[i].isWorking
                                    ? theme.colorScheme.onSurfaceVariant
                                    : AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: barber.schedule[i].isWorking,
                        onChanged: (bool v) => toggleDay(i, v),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          SectionHeader(
            title: 'الإجازات القادمة',
            actionLabel: 'إضافة إجازة',
            onAction: () {
              store.addBarberVacation(
                barber.id,
                '${10 + barber.vacationDates.length} فبراير — إجازة مخططة',
              );
              showAppSnackBar(context, 'تمت إضافة يوم الإجازة.', isSuccess: true);
            },
          ),
          const SizedBox(height: 8),
          if (barber.vacationDates.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('لا توجد إجازات مجدولة.'),
              ),
            )
          else
            for (final String v in barber.vacationDates)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.beach_access_outlined,
                        color: AppColors.gold),
                    title: Text(v),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
