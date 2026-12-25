import '../mock/models/app_models.dart';

/// جميع أسماء المسارات الموحدة في التطبيق (83 شاشة + أداة المعاينة).
class AppRoutes {
  const AppRoutes._();

  // أداة المعاينة المؤقتة
  static const String uiExplorer = '/dev/ui-explorer';

  // 1. التهيئة والمصادقة
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String roleSelection = '/auth/role';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String otp = '/auth/otp';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String completeProfile = '/auth/complete-profile';
  static const String locationPermission = '/auth/location-permission';

  // 2. استكشاف العميل
  static const String customerShell = '/customer';
  static const String customerHome = '/customer/home';
  static const String searchSalons = '/customer/search';
  static const String salonsMap = '/customer/map';
  static const String favorites = '/customer/favorites';
  static const String notifications = '/customer/notifications';
  static const String salonDetails = '/customer/salon-details';
  static const String barberProfile = '/customer/barber-profile';
  static const String smartWaitlist = '/customer/waitlist';
  static const String offerDetails = '/customer/offer-details';

  // 3. كتالوج القصات
  static const String styleCatalog = '/catalog';
  static const String styleDetails = '/catalog/details';
  static const String aiStyleAdvisor = '/catalog/ai-advisor';
  static const String styleArchive = '/catalog/archive';

  // 4. رحلة الحجز والمتابعة
  static const String selectServices = '/booking/services';
  static const String selectBarber = '/booking/barber';
  static const String selectServiceType = '/booking/service-type';
  static const String selectDateTime = '/booking/datetime';
  static const String styleBrief = '/booking/style-brief';
  static const String bookingSummary = '/booking/summary';
  static const String paymentMethod = '/booking/payment';
  static const String bookingConfirmation = '/booking/confirmation';
  static const String myBookings = '/customer/bookings';
  static const String bookingDetails = '/booking/details';
  static const String liveQueue = '/booking/live-queue';
  static const String homeTracking = '/booking/home-tracking';
  static const String rescheduleBooking = '/booking/reschedule';
  static const String cancelBooking = '/booking/cancel';
  static const String reviewBooking = '/booking/review';

  // 5. حساب العميل
  static const String customerProfile = '/customer/profile';
  static const String editProfile = '/customer/profile/edit';
  static const String savedAddresses = '/customer/addresses';
  static const String walletPayments = '/customer/wallet';
  static const String loyaltyCoupons = '/customer/loyalty';
  static const String customerChat = '/customer/chat';
  static const String supportHelp = '/customer/support';
  static const String settings = '/customer/settings';
  static const String aboutLegal = '/customer/about';

  // 6. لوحة الحلاق
  static const String barberShell = '/barber';
  static const String barberDashboard = '/barber/dashboard';
  static const String barberRequests = '/barber/requests';
  static const String barberSchedule = '/barber/schedule';
  static const String barberBookingDetails = '/barber/booking-details';
  static const String barberQrScanner = '/barber/qr-scanner';
  static const String barberServices = '/barber/services';
  static const String barberWorkingHours = '/barber/working-hours';
  static const String barberPortfolio = '/barber/portfolio';
  static const String barberEarnings = '/barber/earnings';
  static const String barberReviews = '/barber/reviews';
  static const String barberAccount = '/barber/account';
  static const String barberVerification = '/barber/verification';
  static const String barberChat = '/barber/chat';

  // 7. صاحب الصالون ومدير المنصة
  static const String ownerShell = '/owner';
  static const String ownerDashboard = '/owner/dashboard';
  static const String ownerBranches = '/owner/branches';
  static const String ownerTeam = '/owner/team';
  static const String ownerCatalog = '/owner/catalog';
  static const String ownerBookings = '/owner/bookings';
  static const String ownerFinance = '/owner/finance';
  static const String ownerReviews = '/owner/reviews';
  static const String ownerSubscription = '/owner/subscription';

  static const String adminShell = '/admin';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminApprovals = '/admin/approvals';
  static const String adminSubscriptions = '/admin/subscriptions';
  static const String adminCatalog = '/admin/catalog';
  static const String adminComplaints = '/admin/complaints';

  // 8. الحالات المشتركة والنظام
  static const String noInternet = '/state/no-internet';
  static const String maintenance = '/state/maintenance';
  static const String forceUpdate = '/state/force-update';
  static const String sessionExpired = '/state/session-expired';
  static const String unauthorized = '/state/unauthorized';
  static const String noShowRestricted = '/state/no-show-restricted';

  static String homeRouteForRole(UserRole role) {
    switch (role) {
      case UserRole.customer:
        return customerShell;
      case UserRole.barber:
        return barberShell;
      case UserRole.salonOwner:
        return ownerShell;
      case UserRole.superAdmin:
        return adminShell;
    }
  }
}
