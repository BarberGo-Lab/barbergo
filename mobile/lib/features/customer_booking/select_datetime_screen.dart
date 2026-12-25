import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/booking_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

/// محرك المواعيد الديناميكي مع قاعدة تناسب المدة (Duration Fit Rule) وقفل HOLD 5 دقائق.
class SelectDateTimeScreen extends StatefulWidget {
  const SelectDateTimeScreen({super.key});

  @override
  State<SelectDateTimeScreen> createState() => _SelectDateTimeScreenState();
}

class _SelectDateTimeScreenState extends State<SelectDateTimeScreen> {
  late DateTime _selectedDate = DateTime.now();
  DateTime? _pickedSlot;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final int duration = store.draftDurationMin;
    final List<DateTime> days = List<DateTime>.generate(
      7,
      (int i) => DateTime.now().add(Duration(days: i)),
    );
    final List<TimeSlotInfo> slots = store.generateSlots(
      date: _selectedDate,
      requiredDurationMin: duration,
      barberId: store.draft.barberId,
    );
    final ThemeData theme = Theme.of(context);
    final int insufficientCount = slots
        .where((TimeSlotInfo s) => s.status == SlotStatus.insufficientDuration)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('التاريخ والموعد')),
      body: Column(
        children: <Widget>[
          BookingStepIndicator(
            currentStep: 4,
            label: 'المدة المطلوبة: ${AppFormatters.duration(duration)}',
          ),
          // شريط الأيام
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, int i) {
                final DateTime d = days[i];
                final bool active = d.year == _selectedDate.year &&
                    d.month == _selectedDate.month &&
                    d.day == _selectedDate.day;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() {
                    _selectedDate = d;
                    _pickedSlot = null;
                  }),
                  child: Container(
                    width: 68,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.charcoal
                          : theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active ? AppColors.gold : theme.colorScheme.outline,
                        width: active ? 1.6 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          AppFormatters.weekdayShort(d),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: active
                                ? AppColors.goldLight
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${d.day}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: active
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Wrap(
              spacing: 12,
              runSpacing: 6,
              children: const <Widget>[
                _LegendDot('متاح', AppColors.success),
                _LegendDot('ذروة', AppColors.warning),
                _LegendDot('محجوز / استراحة', AppColors.statusNoShow),
                _LegendDot('غير كافٍ للمدة', AppColors.error),
              ],
            ),
          ),
          if (insufficientCount > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'قاعدة تناسب المدة: تم تعطيل $insufficientCount فترة لأن الفراغ المتاح أقل من ${AppFormatters.duration(duration)}.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              itemCount: slots.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.9,
              ),
              itemBuilder: (_, int i) {
                final TimeSlotInfo slot = slots[i];
                final bool selected = _pickedSlot != null &&
                    _pickedSlot!.isAtSameMomentAs(slot.startTime);
                final bool selectable = slot.status.isSelectable;
                Color border = theme.colorScheme.outline;
                Color bg = theme.colorScheme.surface;
                if (selected) {
                  border = AppColors.gold;
                  bg = AppColors.gold.withValues(alpha: 0.2);
                } else if (slot.status == SlotStatus.peak) {
                  border = AppColors.warning.withValues(alpha: 0.55);
                } else if (slot.status == SlotStatus.insufficientDuration) {
                  border = AppColors.error.withValues(alpha: 0.4);
                  bg = AppColors.error.withValues(alpha: 0.05);
                } else if (!selectable) {
                  bg = theme.colorScheme.surfaceContainer;
                }

                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: selectable
                      ? () => setState(() => _pickedSlot = slot.startTime)
                      : () => showAppSnackBar(
                            context,
                            slot.reason ?? slot.status.labelAr,
                            isError: true,
                          ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border, width: selected ? 1.8 : 1),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          AppFormatters.time12(slot.startTime),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: selectable
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurfaceVariant,
                            decoration: slot.status == SlotStatus.booked
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (slot.status != SlotStatus.available)
                          Text(
                            slot.status == SlotStatus.insufficientDuration
                                ? 'غير كافٍ'
                                : slot.status.labelAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: slot.status == SlotStatus.peak
                                  ? AppColors.warning
                                  : (slot.status ==
                                          SlotStatus.insufficientDuration
                                      ? AppColors.error
                                      : theme.colorScheme.onSurfaceVariant),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PrimaryButton(
            label: 'قفل الموعد (5 دقائق) والمتابعة',
            icon: Icons.lock_clock_outlined,
            goldAccent: true,
            onPressed: _pickedSlot == null
                ? null
                : () {
                    store.lockDraftSlot(_pickedSlot!);
                    Navigator.of(context).pushNamed(AppRoutes.styleBrief);
                  },
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
