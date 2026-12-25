import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../mock/models/app_models.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

/// شعار BarberGo المرسوم بـ Flutter بدون أي أصول صور خارجية.
class BarberBrandLogo extends StatelessWidget {
  const BarberBrandLogo({
    super.key,
    this.size = 76,
    this.showWordmark = false,
  });

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final Widget badge = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[AppColors.charcoalElevated, AppColors.charcoal],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.75),
          width: 1.8,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(size * 0.26),
              child: CustomPaint(
                painter: _DiagonalPatternPainter(
                  color: AppColors.gold.withValues(alpha: 0.08),
                  spacing: 12,
                ),
              ),
            ),
          ),
          Icon(
            Icons.content_cut_rounded,
            color: AppColors.gold,
            size: size * 0.48,
          ),
        ],
      ),
    );

    if (!showWordmark) return badge;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        badge,
        const SizedBox(height: 12),
        const Text(
          'BarberGo',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
            color: AppColors.goldLight,
          ),
        ),
      ],
    );
  }
}

/// لوحة بصرية محاكاة للصور (صالون / قصة / معرض أعمال / بانر) بنمط هندسي أنيق.
class MockVisualBanner extends StatelessWidget {
  const MockVisualBanner({
    super.key,
    required this.paletteIndex,
    this.icon = Icons.content_cut_rounded,
    this.height,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.label,
    this.topStartBadge,
    this.topEndBadge,
    this.bottomWidget,
    this.iconSize = 38,
  });

  final int paletteIndex;
  final IconData icon;
  final double? height;
  final double? width;
  final BorderRadius borderRadius;
  final String? label;
  final Widget? topStartBadge;
  final Widget? topEndBadge;
  final Widget? bottomWidget;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = AppColors.palette(paletteIndex);
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: colors,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(
              painter: _DiagonalPatternPainter(
                color: AppColors.gold.withValues(alpha: 0.08),
                spacing: 16,
              ),
            ),
            Positioned(
              left: -26,
              top: -26,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      AppColors.gold.withValues(alpha: 0.24),
                      AppColors.gold.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: -20,
              bottom: -24,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.22),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: iconSize,
                      color: AppColors.goldLight,
                    ),
                  ),
                  if (label != null && bottomWidget == null) ...<Widget>[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        label!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (bottomWidget != null)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.72),
                      ],
                    ),
                  ),
                ),
              ),
            if (topStartBadge != null)
              PositionedDirectional(top: 10, start: 10, child: topStartBadge!),
            if (topEndBadge != null)
              PositionedDirectional(top: 10, end: 10, child: topEndBadge!),
            if (bottomWidget != null)
              PositionedDirectional(
                bottom: 10,
                start: 12,
                end: 12,
                child: bottomWidget!,
              ),
          ],
        ),
      ),
    );
  }
}

class MockAvatar extends StatelessWidget {
  const MockAvatar({
    super.key,
    required this.name,
    required this.paletteIndex,
    this.radius = 24,
    this.isOnline,
    this.isVerified = false,
  });

  final String name;
  final int paletteIndex;
  final double radius;
  final bool? isOnline;
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = AppColors.palette(paletteIndex);
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            width: radius * 2,
            height: radius * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: colors,
              ),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.55),
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              AppFormatters.initials(name),
              style: TextStyle(
                color: AppColors.goldLight,
                fontWeight: FontWeight.w800,
                fontSize: radius * 0.68,
              ),
            ),
          ),
          if (isOnline != null)
            PositionedDirectional(
              bottom: 0,
              end: 0,
              child: Container(
                width: radius * 0.52,
                height: radius * 0.52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isOnline! ? AppColors.success : AppColors.statusNoShow,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.surface,
                    width: 2,
                  ),
                ),
              ),
            )
          else if (isVerified)
            PositionedDirectional(
              bottom: -1,
              end: -1,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.surface,
                ),
                child: Icon(
                  Icons.verified_rounded,
                  size: radius * 0.56,
                  color: AppColors.gold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// رمز QR محاكى وحتمي بناءً على كود الحجز.
class MockQrCode extends StatelessWidget {
  const MockQrCode({
    super.key,
    required this.data,
    this.size = 160,
  });

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: CustomPaint(painter: _QrPainter(data)),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.seed);
  final String seed;

  @override
  void paint(Canvas canvas, Size size) {
    const int grid = 19;
    final double cell = size.width / grid;
    final Paint dark = Paint()..color = AppColors.charcoal;
    final Paint gold = Paint()..color = AppColors.goldDark;

    void drawFinder(int r, int c) {
      canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell * 5, cell * 5), dark);
      canvas.drawRect(
        Rect.fromLTWH((c + 1) * cell, (r + 1) * cell, cell * 3, cell * 3),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        Rect.fromLTWH((c + 2) * cell, (r + 2) * cell, cell, cell),
        gold,
      );
    }

    drawFinder(0, 0);
    drawFinder(0, grid - 5);
    drawFinder(grid - 5, 0);

    bool inFinder(int r, int c) {
      if (r < 6 && c < 6) return true;
      if (r < 6 && c >= grid - 6) return true;
      if (r >= grid - 6 && c < 6) return true;
      return false;
    }

    final int hash = seed.codeUnits.fold<int>(17, (int a, int b) => a * 31 + b);
    final math.Random rng = math.Random(hash);
    for (int r = 0; r < grid; r++) {
      for (int c = 0; c < grid; c++) {
        if (inFinder(r, c)) continue;
        final bool isCenter = r >= 7 && r <= 11 && c >= 7 && c <= 11;
        if (isCenter) {
          if (r == 9 && c == 9) {
            canvas.drawRect(
              Rect.fromLTWH(c * cell, r * cell, cell, cell),
              gold,
            );
          } else if ((r + c).isEven) {
            canvas.drawRect(
              Rect.fromLTWH(c * cell, r * cell, cell, cell),
              dark,
            );
          }
          continue;
        }
        if (rng.nextBool()) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell * 0.92, cell * 0.92),
            dark,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) => oldDelegate.seed != seed;
}

/// خريطة القاهرة التفاعلية المحاكاة المرسومة بالكامل بـ Flutter.
class MockCairoMap extends StatelessWidget {
  const MockCairoMap({
    super.key,
    this.salons = const <Salon>[],
    this.selectedSalonId,
    this.onSelectSalon,
    this.userPosition = const Offset(0.58, 0.48),
    this.barberPosition,
    this.onTapMap,
    this.height = 240,
    this.borderRadius = BorderRadius.zero,
    this.showDistrictLabels = true,
  });

  final List<Salon> salons;
  final String? selectedSalonId;
  final ValueChanged<Salon>? onSelectSalon;
  final Offset userPosition;
  final Offset? barberPosition;
  final ValueChanged<Offset>? onTapMap;
  final double height;
  final BorderRadius borderRadius;
  final bool showDistrictLabels;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double w = constraints.maxWidth;
            final double h = constraints.maxHeight;
            return GestureDetector(
              onTapUp: onTapMap == null
                  ? null
                  : (TapUpDetails d) {
                      final double nx = (d.localPosition.dx / w).clamp(0.08, 0.92);
                      final double ny = (d.localPosition.dy / h).clamp(0.1, 0.9);
                      onTapMap!(Offset(nx, ny));
                    },
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CairoMapPainter(
                        isDark: isDark,
                        routeStart: barberPosition != null
                            ? Offset(barberPosition!.dx * w, barberPosition!.dy * h)
                            : null,
                        routeEnd: barberPosition != null
                            ? Offset(userPosition.dx * w, userPosition.dy * h)
                            : null,
                      ),
                    ),
                  ),
                  if (showDistrictLabels) ...<Widget>[
                    _DistrictLabel('مدينة نصر', Offset(w * 0.68, h * 0.42), isDark),
                    _DistrictLabel('مصر الجديدة', Offset(w * 0.62, h * 0.22), isDark),
                    _DistrictLabel('الزمالك', Offset(w * 0.30, h * 0.38), isDark),
                    _DistrictLabel('المعادي', Offset(w * 0.38, h * 0.78), isDark),
                    _DistrictLabel('التجمع', Offset(w * 0.80, h * 0.66), isDark),
                    _DistrictLabel('المهندسين', Offset(w * 0.14, h * 0.32), isDark),
                  ],
                  // دبابيس الصالونات
                  for (final Salon salon in salons)
                    Positioned(
                      left: (salon.mapX * w - 42).clamp(4, math.max(4, w - 88)),
                      top: (salon.mapY * h - 18).clamp(4, math.max(4, h - 40)),
                      child: GestureDetector(
                        onTap: () => onSelectSalon?.call(salon),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: salon.id == selectedSalonId
                                ? AppColors.gold
                                : (isDark
                                    ? AppColors.charcoal
                                    : AppColors.charcoalSoft),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: salon.id == selectedSalonId
                                  ? Colors.white
                                  : AppColors.gold.withValues(alpha: 0.8),
                              width: salon.id == selectedSalonId ? 2 : 1.2,
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.content_cut_rounded,
                                size: 12,
                                color: salon.id == selectedSalonId
                                    ? AppColors.charcoal
                                    : AppColors.gold,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                AppFormatters.rating(salon.avgRating),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: salon.id == selectedSalonId
                                      ? AppColors.charcoal
                                      : Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  // موقع العميل الحالي
                  Positioned(
                    left: (userPosition.dx * w - 13).clamp(0, math.max(0, w - 26)),
                    top: (userPosition.dy * h - 13).clamp(0, math.max(0, h - 26)),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.info.withValues(alpha: 0.25),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.info,
                          border: Border.all(color: Colors.white, width: 2.2),
                        ),
                      ),
                    ),
                  ),
                  // موقع الحلاق (في تتبع الخدمة المنزلية)
                  if (barberPosition != null)
                    Positioned(
                      left: (barberPosition!.dx * w - 18).clamp(0, math.max(0, w - 36)),
                      top: (barberPosition!.dy * h - 18).clamp(0, math.max(0, h - 36)),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.gold,
                          border: Border.all(color: AppColors.charcoal, width: 2.4),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppColors.gold.withValues(alpha: 0.5),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.two_wheeler_rounded,
                          size: 18,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ),
                  PositionedDirectional(
                    bottom: 8,
                    end: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: (isDark ? Colors.black : Colors.white)
                            .withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'خريطة القاهرة (محاكاة)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DistrictLabel extends StatelessWidget {
  const _DistrictLabel(this.text, this.offset, this.isDark);
  final String text;
  final Offset offset;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: offset.dx,
      top: offset.dy,
      child: IgnorePointer(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: isDark
                ? Colors.white.withValues(alpha: 0.42)
                : Colors.black.withValues(alpha: 0.42),
          ),
        ),
      ),
    );
  }
}

class _CairoMapPainter extends CustomPainter {
  const _CairoMapPainter({
    required this.isDark,
    this.routeStart,
    this.routeEnd,
  });

  final bool isDark;
  final Offset? routeStart;
  final Offset? routeEnd;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint bg = Paint()
      ..color = isDark ? const Color(0xFF1A1E24) : const Color(0xFFECEAE2);
    canvas.drawRect(Offset.zero & size, bg);

    // مساحات خضراء (حدائق)
    final Paint park = Paint()
      ..color = isDark ? const Color(0xFF1E2D24) : const Color(0xFFD6E4D4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.46, size.height * 0.28, size.width * 0.14, size.height * 0.16),
        const Radius.circular(18),
      ),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.72, size.height * 0.74, size.width * 0.18, size.height * 0.14),
        const Radius.circular(18),
      ),
      park,
    );

    // نهر النيل
    final Paint nile = Paint()
      ..color = isDark ? const Color(0xFF173142) : const Color(0xFFB7D6EA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;
    final Path nilePath = Path()
      ..moveTo(size.width * 0.36, -10)
      ..cubicTo(
        size.width * 0.26,
        size.height * 0.30,
        size.width * 0.42,
        size.height * 0.58,
        size.width * 0.28,
        size.height + 10,
      );
    canvas.drawPath(nilePath, nile);

    // شبكة طرق فرعية
    final Paint minorRoad = Paint()
      ..color = isDark ? const Color(0xFF252A32) : const Color(0xFFDFDCD2)
      ..strokeWidth = 1.6;
    for (double i = 0.1; i < 1; i += 0.14) {
      canvas.drawLine(
        Offset(0, size.height * i),
        Offset(size.width, size.height * i),
        minorRoad,
      );
      canvas.drawLine(
        Offset(size.width * i, 0),
        Offset(size.width * i, size.height),
        minorRoad,
      );
    }

    // طرق رئيسية (الدائري / صلاح سالم / النصر)
    final Paint majorRoad = Paint()
      ..color = isDark ? const Color(0xFF333944) : Colors.white
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, size.height * 0.46),
      Offset(size.width, size.height * 0.54),
      majorRoad,
    );
    canvas.drawLine(
      Offset(size.width * 0.56, 0),
      Offset(size.width * 0.66, size.height),
      majorRoad,
    );
    canvas.drawLine(
      Offset(size.width * 0.18, size.height * 0.2),
      Offset(size.width * 0.88, size.height * 0.28),
      majorRoad,
    );
    canvas.drawLine(
      Offset(size.width * 0.22, size.height * 0.84),
      Offset(size.width * 0.94, size.height * 0.7),
      majorRoad,
    );

    // مسار تتبع الحلاق المنزلي
    if (routeStart != null && routeEnd != null) {
      final Paint route = Paint()
        ..color = AppColors.gold
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final Path p = Path()
        ..moveTo(routeStart!.dx, routeStart!.dy)
        ..quadraticBezierTo(
          (routeStart!.dx + routeEnd!.dx) / 2 + 24,
          (routeStart!.dy + routeEnd!.dy) / 2 - 28,
          routeEnd!.dx,
          routeEnd!.dy,
        );
      canvas.drawPath(p, route);
    }
  }

  @override
  bool shouldRepaint(covariant _CairoMapPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.routeStart != routeStart ||
      oldDelegate.routeEnd != routeEnd;
}

/// إطار ماسح QR محاكى مع خط مسح متحرك.
class MockQrScannerFrame extends StatefulWidget {
  const MockQrScannerFrame({super.key, this.size = 240});
  final double size;

  @override
  State<MockQrScannerFrame> createState() => _MockQrScannerFrameState();
}

class _MockQrScannerFrameState extends State<MockQrScannerFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(painter: _ScannerCornersPainter()),
          ),
          Center(
            child: Icon(
              Icons.qr_code_2_rounded,
              size: widget.size * 0.48,
              color: Colors.white.withValues(alpha: 0.14),
            ),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, _) {
              final double top = 16 + (_controller.value * (widget.size - 34));
              return Positioned(
                top: top,
                left: 16,
                right: 16,
                child: Container(
                  height: 2.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        AppColors.gold.withValues(alpha: 0.0),
                        AppColors.gold,
                        AppColors.goldLight,
                        AppColors.gold,
                        AppColors.gold.withValues(alpha: 0.0),
                      ],
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.65),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ScannerCornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = AppColors.gold
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const double len = 30;
    // أعلى يسار
    canvas.drawPath(Path()..moveTo(0, len)..lineTo(0, 0)..lineTo(len, 0), p);
    // أعلى يمين
    canvas.drawPath(
      Path()..moveTo(size.width - len, 0)..lineTo(size.width, 0)..lineTo(size.width, len),
      p,
    );
    // أسفل يسار
    canvas.drawPath(
      Path()..moveTo(0, size.height - len)..lineTo(0, size.height)..lineTo(len, size.height),
      p,
    );
    // أسفل يمين
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, size.height)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width, size.height - len),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DiagonalPatternPainter extends CustomPainter {
  const _DiagonalPatternPainter({required this.color, this.spacing = 16});
  final Color color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = -size.height; x < size.width + size.height; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DiagonalPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.spacing != spacing;
}
