import 'package:material_ui/material_ui.dart';

/// لوحة الألوان الموحدة لتطبيق BarberGo (فحمي داكن + ذهبي دافئ + ألوان دلالية).
class AppColors {
  const AppColors._();

  // ألوان الهوية الأساسية
  static const Color charcoal = Color(0xFF141619);
  static const Color charcoalSoft = Color(0xFF1E2025);
  static const Color charcoalElevated = Color(0xFF272A32);
  static const Color gold = Color(0xFFD4A056);
  static const Color goldLight = Color(0xFFE7C284);
  static const Color goldDark = Color(0xFFA67834);

  // الأسطح والخلفيات (الوضع الفاتح)
  static const Color lightBackground = Color(0xFFF8F7F4);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEFEDE7);
  static const Color lightBorder = Color(0xFFE4E0D5);
  static const Color lightTextPrimary = Color(0xFF17191D);
  static const Color lightTextSecondary = Color(0xFF5F6470);

  // الأسطح والخلفيات (الوضع الداكن)
  static const Color darkBackground = Color(0xFF141619);
  static const Color darkSurface = Color(0xFF1E2025);
  static const Color darkSurfaceVariant = Color(0xFF282B33);
  static const Color darkBorder = Color(0xFF343842);
  static const Color darkTextPrimary = Color(0xFFF5F4F0);
  static const Color darkTextSecondary = Color(0xFFA4A9B4);

  // ألوان دلالية لحالات الحجز والنظام
  static const Color statusHold = Color(0xFF8B6F47);
  static const Color statusPending = Color(0xFFD97706);
  static const Color statusConfirmed = Color(0xFF2563EB);
  static const Color statusOnTheWay = Color(0xFF0891B2);
  static const Color statusCheckedIn = Color(0xFF7C3AED);
  static const Color statusInProgress = Color(0xFF0D9488);
  static const Color statusCompleted = Color(0xFF16A34A);
  static const Color statusCancelled = Color(0xFFDC2626);
  static const Color statusNoShow = Color(0xFF6B7280);

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // تدرجات بصرية للبطاقات والمعارض المحاكاة (دون الحاجة لصور خارجية)
  static const List<List<Color>> mockPalettes = <List<Color>>[
    <Color>[Color(0xFF1C2026), Color(0xFF3A2E1E)], // فحمي ذهبي
    <Color>[Color(0xFF232730), Color(0xFF4F3B24)], // برونزي كلاسيك
    <Color>[Color(0xFF182226), Color(0xFF28434A)], // بترولي راقٍ
    <Color>[Color(0xFF241D1B), Color(0xFF5A3728)], // جلد دافئ
    <Color>[Color(0xFF1E1F29), Color(0xFF3D3554)], // أردوازي ليلي
    <Color>[Color(0xFF1A241E), Color(0xFF2E4D3B)], // زمردي داكن
    <Color>[Color(0xFF2A2118), Color(0xFF6E4E26)], // عنبر غني
    <Color>[Color(0xFF202225), Color(0xFF444954)], // جرافيت عصري
  ];

  static List<Color> palette(int index) {
    return mockPalettes[index.abs() % mockPalettes.length];
  }
}
