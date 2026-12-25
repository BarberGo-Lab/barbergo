import 'package:material_ui/material_ui.dart';

import '../../mock/models/app_models.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'mock_artwork.dart';
import 'status_badge.dart';

class SalonCard extends StatelessWidget {
  const SalonCard({
    super.key,
    required this.salon,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    this.compact = false,
  });

  final Salon salon;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            MockVisualBanner(
              paletteIndex: salon.paletteIndex,
              icon: Icons.storefront_rounded,
              height: compact ? 116 : 148,
              borderRadius: BorderRadius.zero,
              iconSize: compact ? 28 : 34,
              topStartBadge: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.star_rounded, size: 14, color: AppColors.gold),
                    const SizedBox(width: 3),
                    Text(
                      '${AppFormatters.rating(salon.avgRating)} (${salon.reviewsCount})',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              topEndBadge: Material(
                color: Colors.black.withValues(alpha: 0.45),
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onToggleFavorite,
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 18,
                      color: isFavorite ? const Color(0xFFF87171) : Colors.white,
                    ),
                  ),
                ),
              ),
              bottomWidget: Row(
                children: <Widget>[
                  StatusPill(
                    label: salon.isOpenNow ? 'مفتوح الآن' : 'مغلق',
                    color: salon.isOpenNow ? AppColors.success : AppColors.error,
                    compact: true,
                  ),
                  const SizedBox(width: 6),
                  if (salon.supportsHomeService)
                    const StatusPill(
                      label: 'خدمة منزلية',
                      color: AppColors.goldLight,
                      compact: true,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    salon.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          '${salon.district} • ${AppFormatters.distance(salon.distanceKm)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'يبدأ من ${AppFormatters.price(salon.startingPrice)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      if (salon.isOpenNow)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'انتظار ~${salon.queueWaitMinutes} د',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BarberCard extends StatelessWidget {
  const BarberCard({
    super.key,
    required this.barber,
    required this.onTap,
    this.trailing,
    this.selected = false,
  });

  final Barber barber;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? AppColors.gold : theme.colorScheme.outline,
          width: selected ? 1.8 : 1,
        ),
      ),
      color: selected ? AppColors.gold.withValues(alpha: 0.08) : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              MockAvatar(
                name: barber.name,
                paletteIndex: barber.paletteIndex,
                radius: 26,
                isOnline: barber.isAvailable,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            barber.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        if (barber.isVerified) ...<Widget>[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: AppColors.gold,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      barber.specialty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: <Widget>[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${AppFormatters.rating(barber.avgRating)} (${barber.reviewsCount})',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                        Text(
                          'خبرة ${barber.yearsExperience} سنوات',
                          style: theme.textTheme.labelSmall,
                        ),
                        Text(
                          barber.isAvailable
                              ? 'متاح • ${barber.nextAvailableLabel}'
                              : 'مشغول • ${barber.nextAvailableLabel}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: barber.isAvailable
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.service,
    this.selected = false,
    this.onTap,
    this.trailing,
  });

  final BarberService service;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: selected ? AppColors.gold.withValues(alpha: 0.1) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppColors.gold : theme.colorScheme.outline,
          width: selected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(service.icon, color: AppColors.gold, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      service.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      service.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          AppFormatters.price(service.price),
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              AppFormatters.duration(service.durationMinutes),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: 8),
                trailing!,
              ] else if (onTap != null) ...<Widget>[
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.add_circle_outline_rounded,
                  color: selected
                      ? AppColors.gold
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    required this.salonName,
    required this.barberName,
    required this.servicesSummary,
    required this.onTap,
    this.showCustomerInstead = false,
    this.footer,
  });

  final Booking booking;
  final String salonName;
  final String barberName;
  final String servicesSummary;
  final VoidCallback onTap;
  final bool showCustomerInstead;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '#${booking.code} • ${AppFormatters.shortDate(booking.startTime)} ${AppFormatters.time12(booking.effectiveStartTime)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  BookingStatusBadge(status: booking.status, compact: true),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                showCustomerInstead ? booking.customerName : salonName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                showCustomerInstead
                    ? '$servicesSummary • ${booking.customerPhone}'
                    : 'الحلاق: $barberName • $servicesSummary',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  StatusPill(
                    label: booking.serviceType.labelAr,
                    color: booking.serviceType == ServiceType.homeService
                        ? AppColors.statusOnTheWay
                        : theme.colorScheme.onSurfaceVariant,
                    icon: booking.serviceType.icon,
                    compact: true,
                  ),
                  StatusPill(
                    label: AppFormatters.duration(booking.totalDurationMin),
                    color: AppColors.gold,
                    compact: true,
                  ),
                  if (booking.estimatedDelayMin > 0)
                    StatusPill(
                      label: 'تأخير +${booking.estimatedDelayMin} د',
                      color: AppColors.warning,
                      icon: Icons.update_rounded,
                      compact: true,
                    ),
                  Text(
                    AppFormatters.price(booking.totalPrice),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              if (footer != null) ...<Widget>[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(),
                ),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class StyleCatalogCard extends StatelessWidget {
  const StyleCatalogCard({
    super.key,
    required this.style,
    required this.onTap,
    this.selected = false,
  });

  final CatalogStyle style;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? AppColors.gold : theme.colorScheme.outline,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: MockVisualBanner(
                paletteIndex: style.paletteIndex,
                icon: style.icon,
                iconSize: 30,
                borderRadius: BorderRadius.zero,
                topStartBadge: StatusPill(
                  label: style.category,
                  color: AppColors.goldLight,
                  compact: true,
                ),
                topEndBadge: selected
                    ? const CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.gold,
                        child: Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: AppColors.charcoal,
                        ),
                      )
                    : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    style.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'المدة المقترحة: ${AppFormatters.duration(style.recommendedDurationMin)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
