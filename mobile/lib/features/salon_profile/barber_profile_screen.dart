import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class BarberProfileScreen extends StatelessWidget {
  const BarberProfileScreen({super.key, this.barberId});
  final String? barberId;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final Barber barber = store.barberById(barberId) ?? store.allBarbers.first;
    final Salon? salon = store.salonById(barber.salonId);
    final List<Review> reviews = store.reviewsForBarber(barber.id);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('ملف الحلاق')),
      body: StateViewWrapper(
        skeletonKind: SkeletonKind.detail,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    MockAvatar(
                      name: barber.name,
                      paletteIndex: barber.paletteIndex,
                      radius: 42,
                      isOnline: barber.isAvailable,
                    ),
                    const SizedBox(height: 12),
                    Text(barber.name, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(barber.specialty, style: theme.textTheme.bodySmall),
                    if (salon != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        salon.name,
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _StatMini(
                            'التقييم',
                            '${AppFormatters.rating(barber.avgRating)} ★',
                          ),
                        ),
                        Expanded(
                          child: _StatMini(
                            'الخبرة',
                            '${barber.yearsExperience} سنوات',
                          ),
                        ),
                        Expanded(
                          child: _StatMini(
                            'التقييمات',
                            '${barber.reviewsCount}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      barber.bio,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            const SectionHeader(
              title: 'معرض الأعمال (Portfolio)',
              subtitle: 'اضغط على أي عمل للمعاينة المكبّرة',
            ),
            const SizedBox(height: 10),
            if (barber.portfolio.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: Text('لم يضف الحلاق أعمالاً بعد.')),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: barber.portfolio.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.95,
                ),
                itemBuilder: (_, int i) {
                  final PortfolioItem item = barber.portfolio[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (BuildContext ctx) => Dialog(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              MockVisualBanner(
                                paletteIndex: item.paletteIndex,
                                icon: item.icon,
                                height: 220,
                                iconSize: 56,
                              ),
                              const SizedBox(height: 12),
                              Text(item.title, style: theme.textTheme.titleMedium),
                              Text(
                                '${item.category} • ${item.likes} إعجاب',
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 12),
                              PrimaryButton(
                                label: 'إغلاق',
                                onPressed: () => Navigator.pop(ctx),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    child: MockVisualBanner(
                      paletteIndex: item.paletteIndex,
                      icon: item.icon,
                      iconSize: 30,
                      bottomWidget: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 18),
            const SectionHeader(
              title: 'مواعيد العمل المستقلة',
              subtitle: 'تشمل أيام الإجازة وفترات الراحة',
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: barber.schedule.map((BarberDaySchedule d) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: 72,
                            child: Text(d.dayName, style: theme.textTheme.titleSmall),
                          ),
                          Expanded(
                            child: Text(
                              d.isWorking
                                  ? '${d.startHour} - ${d.endHour} (راحة ${d.breakStart})'
                                  : 'إجازة أسبوعية',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: d.isWorking
                                    ? theme.colorScheme.onSurface
                                    : AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            if (reviews.isNotEmpty) ...<Widget>[
              const SizedBox(height: 18),
              SectionHeader(title: 'تقييمات الحلاق (${reviews.length})'),
              const SizedBox(height: 8),
              for (final Review r in reviews)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(r.customerName,
                                    style: theme.textTheme.titleSmall),
                              ),
                              Text(
                                '${r.barberRating}/5 ★',
                                style: const TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(r.comment, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: <Widget>[
              if (!barber.isAvailable)
                Expanded(
                  child: SecondaryButton(
                    label: 'قائمة الانتظار',
                    icon: Icons.notifications_active_outlined,
                    onPressed: () {
                      store.joinWaitlist(
                        salonId: barber.salonId,
                        barberId: barber.id,
                        preferredWindow: 'أقرب موعد متاح',
                      );
                      Navigator.of(context).pushNamed(AppRoutes.smartWaitlist);
                    },
                  ),
                )
              else
                Expanded(
                  child: PrimaryButton(
                    label: 'احجز مع ${barber.name}',
                    goldAccent: true,
                    onPressed: () {
                      store.startBooking(
                        salonId: barber.salonId,
                        barberId: barber.id,
                      );
                      Navigator.of(context).pushNamed(AppRoutes.selectServices);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  const _StatMini(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(value, style: Theme.of(context).textTheme.titleMedium),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
