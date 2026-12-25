/// إعدادات التطبيق العامة وثوابت المحاكاة المحلية.
/// لفصل أداة معاينة الشاشات عند الانتقال للإنتاج:
/// اجعل [kEnableUiExplorer] = false واحذف مجلد `lib/dev_preview/`.
const bool kEnableUiExplorer = true;

class AppConfig {
  const AppConfig._();

  static const String appName = 'BarberGo';
  static const String appTagline = 'احجز حلاقتك.. وتابع دورك لحظياً';
  static const String appVersion = '1.0.0+1';
  static const String currency = 'ج.م';

  // مفاتيح المحاكاة التجريبية
  static const String demoOtpCode = '1234';
  static const String demoPercentCoupon = 'BARBER20';
  static const String demoFixedCoupon = 'CAIRO50';
  static const int bookingHoldSeconds = 5 * 60; // 5 دقائق
  static const int queueDelayStepMinutes = 15; // تأخير متسلسل +15 دقيقة
  static const int maxNoShowsBeforeRestriction = 3;
  static const int freeCancelHoursBefore = 2;
  static const int reviewWindowDays = 7;
  static const int homeServiceFee = 80;
  static const double mockDepositRatio = 0.25;
}
