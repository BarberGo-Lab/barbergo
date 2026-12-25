import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

/// أرشيف الصور المرجعية السابقة مع زر "احجز نفس قصتي الأخيرة (Rebook Last Cut)".
class StyleArchiveScreen extends StatelessWidget {
  const StyleArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Booking> archived = store.customerBookings
        .where((Booking b) =>
            b.status == BookingStatus.completed &&
            (b.catalogStyleId != null || b.referenceImageLabel != null))
        .toList();
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('أرشيف القصات المرجعية')),
      body: StateViewWrapper(
        isEmpty: archived.isEmpty,
        emptyIcon: Icons.photo_library_outlined,
        emptyTitle: 'لا توجد قصات مؤرشفة بعد',
        emptySubtitle:
            'بعد إتمام أي حجز بصورة مرجعية أو قصة من الكتالوج سيُحفظ هنا لإعادة الحجز بضغطة واحدة.',
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: archived.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, int i) {
            final Booking b = archived[i];
            final CatalogStyle? style = store.styleById(b.catalogStyleId);
            final Barber? barber = store.barberById(b.barberId);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        MockVisualBanner(
                          paletteIndex: style?.paletteIndex ?? (i + 1),
                          icon: style?.icon ?? Icons.image_outlined,
                          width: 72,
                          height: 72,
                          iconSize: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                style?.title ??
                                    b.referenceImageLabel ??
                                    'قصة مخصصة',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'الحلاق: ${barber?.name ?? ''} • ${AppFormatters.fullDate(b.startTime)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                              if (b.referenceCompressedKb != null)
                                Text(
                                  'صورة مرجعية مضغوطة (${b.referenceCompressedKb} KB)',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (b.notes != null) ...<Widget>[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'ملاحظاتك: ${b.notes}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'احجز نفس القصة (Rebook)',
                      icon: Icons.event_repeat_rounded,
                      onPressed: () {
                        store.rebookFromBooking(b);
                        Navigator.of(context).pushNamed(AppRoutes.selectDateTime);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
