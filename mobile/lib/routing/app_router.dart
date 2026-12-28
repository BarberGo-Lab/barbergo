import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../dev_preview/ui_explorer_screen.dart';
import '../features/barber_provider/barber_account_screen.dart';
import '../features/barber_provider/barber_active_booking_screen.dart';
import '../features/barber_provider/barber_chat_screen.dart';
import '../features/barber_provider/barber_dashboard_screen.dart';
import '../features/barber_provider/barber_earnings_screen.dart';
import '../features/barber_provider/barber_portfolio_screen.dart';
import '../features/barber_provider/barber_qr_scanner_screen.dart';
import '../features/barber_provider/barber_requests_screen.dart';
import '../features/barber_provider/barber_reviews_screen.dart';
import '../features/barber_provider/barber_schedule_screen.dart';
import '../features/barber_provider/barber_services_screen.dart';
import '../features/barber_provider/barber_shell_screen.dart';
import '../features/barber_provider/barber_verification_screen.dart';
import '../features/barber_provider/barber_working_hours_screen.dart';
import '../features/customer_booking/booking_confirmation_screen.dart';
import '../features/customer_booking/booking_summary_screen.dart';
import '../features/customer_booking/payment_method_screen.dart';
import '../features/customer_booking/select_barber_screen.dart';
import '../features/customer_booking/select_datetime_screen.dart';
import '../features/customer_booking/select_service_type_screen.dart';
import '../features/customer_booking/select_services_screen.dart';
import '../features/customer_booking/style_brief_screen.dart';
import '../features/customer_home/customer_home_screen.dart';
import '../features/customer_home/customer_shell_screen.dart';
import '../features/customer_home/favorites_screen.dart';
import '../features/customer_home/notifications_screen.dart';
import '../features/customer_home/offer_details_screen.dart';
import '../features/customer_home/salons_map_screen.dart';
import '../features/customer_home/search_salons_screen.dart';
import '../features/customer_home/smart_waitlist_screen.dart';
import '../features/live_queue/booking_details_screen.dart';
import '../features/live_queue/cancel_booking_screen.dart';
import '../features/live_queue/home_service_tracking_screen.dart';
import '../features/live_queue/live_queue_tracker_screen.dart';
import '../features/live_queue/my_bookings_screen.dart';
import '../features/live_queue/reschedule_booking_screen.dart';
import '../features/live_queue/review_booking_screen.dart';
import '../features/salon_profile/barber_profile_screen.dart';
import '../features/salon_profile/salon_details_screen.dart';
import '../features/customer_profile/about_legal_screen.dart';
import '../features/customer_profile/customer_chat_screen.dart';
import '../features/customer_profile/customer_profile_screen.dart';
import '../features/customer_profile/edit_profile_screen.dart';
import '../features/customer_profile/loyalty_coupons_screen.dart';
import '../features/customer_profile/saved_addresses_screen.dart';
import '../features/customer_profile/settings_screen.dart';
import '../features/customer_profile/support_help_screen.dart';
import '../features/customer_profile/wallet_payments_screen.dart';
import '../features/onboarding_auth/complete_profile_screen.dart';
import '../features/auth/presentation/ui/forgot_password_screen.dart';
import '../features/onboarding_auth/location_permission_screen.dart';
import '../features/auth/presentation/ui/login_screen.dart';
import '../features/onboarding_auth/onboarding_screen.dart';
import '../features/auth/presentation/ui/otp_verification_screen.dart';
import '../features/auth/presentation/ui/register_screen.dart';
import '../features/auth/presentation/ui/reset_password_screen.dart';
import '../features/onboarding_auth/role_selection_screen.dart';
import '../features/onboarding_auth/splash_screen.dart';
import '../features/shared_states/force_update_screen.dart';
import '../features/shared_states/maintenance_screen.dart';
import '../features/shared_states/no_internet_screen.dart';
import '../features/shared_states/no_show_restricted_screen.dart';
import '../features/shared_states/session_expired_screen.dart';
import '../features/shared_states/unauthorized_screen.dart';
import '../features/shop_owner_admin/admin_complaints_screen.dart';
import '../features/shop_owner_admin/admin_dashboard_screen.dart';
import '../features/shop_owner_admin/admin_global_catalog_screen.dart';
import '../features/shop_owner_admin/admin_salon_approvals_screen.dart';
import '../features/shop_owner_admin/admin_shell_screen.dart';
import '../features/shop_owner_admin/admin_subscriptions_screen.dart';
import '../features/shop_owner_admin/owner_bookings_screen.dart';
import '../features/shop_owner_admin/owner_branches_screen.dart';
import '../features/shop_owner_admin/owner_catalog_offers_screen.dart';
import '../features/shop_owner_admin/owner_dashboard_screen.dart';
import '../features/shop_owner_admin/owner_finance_screen.dart';
import '../features/shop_owner_admin/owner_reviews_complaints_screen.dart';
import '../features/shop_owner_admin/owner_shell_screen.dart';
import '../features/shop_owner_admin/owner_subscription_screen.dart';
import '../features/shop_owner_admin/owner_team_screen.dart';
import '../features/style_catalog/ai_style_advisor_screen.dart';
import '../features/style_catalog/style_archive_screen.dart';
import '../features/style_catalog/style_catalog_screen.dart';
import '../features/style_catalog/style_details_screen.dart';
import 'app_routes.dart';

class AppRouter {
  const AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Object? args = settings.arguments;
    final String? strArg = args is String ? args : null;
    final int intArg = args is int ? args : 0;
    final Map<String, dynamic>? mapArg =
        args is Map<String, dynamic> ? args : null;

    Widget page;
    switch (settings.name) {
      case AppRoutes.uiExplorer:
        page = kEnableUiExplorer
            ? const UiExplorerScreen()
            : const UnauthorizedScreen();

      // 1. التهيئة والمصادقة
      case AppRoutes.splash:
        page = const SplashScreen();
      case AppRoutes.onboarding:
        page = const OnboardingScreen();
      case AppRoutes.roleSelection:
        page = const RoleSelectionScreen();
      case AppRoutes.login:
        page = const LoginScreen();
      case AppRoutes.register:
        page = const RegisterScreen();
      case AppRoutes.otp:
        page = OtpVerificationScreen(
          phone: (mapArg?['phone'] as String?) ?? '01012345678',
          flow: (mapArg?['flow'] as String?) ?? 'login',
        );
      case AppRoutes.forgotPassword:
        page = const ForgotPasswordScreen();
      case AppRoutes.resetPassword:
        page = const ResetPasswordScreen();
      case AppRoutes.completeProfile:
        page = const CompleteProfileScreen();
      case AppRoutes.locationPermission:
        page = const LocationPermissionScreen();

      // 2. استكشاف العميل
      case AppRoutes.customerShell:
        page = CustomerShellScreen(initialIndex: intArg);
      case AppRoutes.customerHome:
        page = const CustomerHomeScreen();
      case AppRoutes.searchSalons:
        page = const SearchSalonsScreen();
      case AppRoutes.salonsMap:
        page = const SalonsMapScreen();
      case AppRoutes.favorites:
        page = const FavoritesScreen();
      case AppRoutes.notifications:
        page = const NotificationsScreen();
      case AppRoutes.salonDetails:
        page = SalonDetailsScreen(salonId: strArg);
      case AppRoutes.barberProfile:
        page = BarberProfileScreen(barberId: strArg);
      case AppRoutes.smartWaitlist:
        page = const SmartWaitlistScreen();
      case AppRoutes.offerDetails:
        page = OfferDetailsScreen(offerId: strArg);

      // 3. كتالوج القصات
      case AppRoutes.styleCatalog:
        page = const StyleCatalogScreen();
      case AppRoutes.styleDetails:
        page = StyleDetailsScreen(styleId: strArg);
      case AppRoutes.aiStyleAdvisor:
        page = const AiStyleAdvisorScreen();
      case AppRoutes.styleArchive:
        page = const StyleArchiveScreen();

      // 4. رحلة الحجز والمتابعة
      case AppRoutes.selectServices:
        page = const SelectServicesScreen();
      case AppRoutes.selectBarber:
        page = const SelectBarberScreen();
      case AppRoutes.selectServiceType:
        page = const SelectServiceTypeScreen();
      case AppRoutes.selectDateTime:
        page = const SelectDateTimeScreen();
      case AppRoutes.styleBrief:
        page = const StyleBriefScreen();
      case AppRoutes.bookingSummary:
        page = const BookingSummaryScreen();
      case AppRoutes.paymentMethod:
        page = const PaymentMethodScreen();
      case AppRoutes.bookingConfirmation:
        page = BookingConfirmationScreen(bookingId: strArg);
      case AppRoutes.myBookings:
        page = const MyBookingsScreen();
      case AppRoutes.bookingDetails:
        page = BookingDetailsScreen(bookingId: strArg);
      case AppRoutes.liveQueue:
        page = LiveQueueTrackerScreen(bookingId: strArg);
      case AppRoutes.homeTracking:
        page = HomeServiceTrackingScreen(bookingId: strArg);
      case AppRoutes.rescheduleBooking:
        page = RescheduleBookingScreen(bookingId: strArg);
      case AppRoutes.cancelBooking:
        page = CancelBookingScreen(bookingId: strArg);
      case AppRoutes.reviewBooking:
        page = ReviewBookingScreen(bookingId: strArg);

      // 5. حساب العميل
      case AppRoutes.customerProfile:
        page = const CustomerProfileScreen();
      case AppRoutes.editProfile:
        page = const EditProfileScreen();
      case AppRoutes.savedAddresses:
        page = const SavedAddressesScreen();
      case AppRoutes.walletPayments:
        page = const WalletPaymentsScreen();
      case AppRoutes.loyaltyCoupons:
        page = const LoyaltyCouponsScreen();
      case AppRoutes.customerChat:
        page = const CustomerChatScreen();
      case AppRoutes.supportHelp:
        page = const SupportHelpScreen();
      case AppRoutes.settings:
        page = const SettingsScreen();
      case AppRoutes.aboutLegal:
        page = const AboutLegalScreen();

      // 6. لوحة الحلاق
      case AppRoutes.barberShell:
        page = BarberShellScreen(initialIndex: intArg);
      case AppRoutes.barberDashboard:
        page = const BarberDashboardScreen();
      case AppRoutes.barberRequests:
        page = const BarberRequestsScreen();
      case AppRoutes.barberSchedule:
        page = const BarberScheduleScreen();
      case AppRoutes.barberBookingDetails:
        page = BarberActiveBookingScreen(bookingId: strArg);
      case AppRoutes.barberQrScanner:
        page = const BarberQrScannerScreen();
      case AppRoutes.barberServices:
        page = const BarberServicesScreen();
      case AppRoutes.barberWorkingHours:
        page = const BarberWorkingHoursScreen();
      case AppRoutes.barberPortfolio:
        page = const BarberPortfolioScreen();
      case AppRoutes.barberEarnings:
        page = const BarberEarningsScreen();
      case AppRoutes.barberReviews:
        page = const BarberReviewsScreen();
      case AppRoutes.barberAccount:
        page = const BarberAccountScreen();
      case AppRoutes.barberVerification:
        page = const BarberVerificationScreen();
      case AppRoutes.barberChat:
        page = const BarberChatScreen();

      // 7. صاحب الصالون ومدير المنصة
      case AppRoutes.ownerShell:
        page = OwnerShellScreen(initialIndex: intArg);
      case AppRoutes.ownerDashboard:
        page = const OwnerDashboardScreen();
      case AppRoutes.ownerBranches:
        page = const OwnerBranchesScreen();
      case AppRoutes.ownerTeam:
        page = const OwnerTeamScreen();
      case AppRoutes.ownerCatalog:
        page = const OwnerCatalogOffersScreen();
      case AppRoutes.ownerBookings:
        page = const OwnerBookingsScreen();
      case AppRoutes.ownerFinance:
        page = const OwnerFinanceScreen();
      case AppRoutes.ownerReviews:
        page = const OwnerReviewsComplaintsScreen();
      case AppRoutes.ownerSubscription:
        page = const OwnerSubscriptionScreen();
      case AppRoutes.adminShell:
        page = AdminShellScreen(initialIndex: intArg);
      case AppRoutes.adminDashboard:
        page = const AdminDashboardScreen();
      case AppRoutes.adminApprovals:
        page = const AdminSalonApprovalsScreen();
      case AppRoutes.adminSubscriptions:
        page = const AdminSubscriptionsScreen();
      case AppRoutes.adminCatalog:
        page = const AdminGlobalCatalogScreen();
      case AppRoutes.adminComplaints:
        page = const AdminComplaintsScreen();

      // 8. الحالات المشتركة والنظام
      case AppRoutes.noInternet:
        page = const NoInternetScreen();
      case AppRoutes.maintenance:
        page = const MaintenanceScreen();
      case AppRoutes.forceUpdate:
        page = const ForceUpdateScreen();
      case AppRoutes.sessionExpired:
        page = const SessionExpiredScreen();
      case AppRoutes.unauthorized:
        page = const UnauthorizedScreen();
      case AppRoutes.noShowRestricted:
        page = const NoShowRestrictedScreen();

      default:
        page = const SplashScreen();
    }

    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => page,
    );
  }
}
