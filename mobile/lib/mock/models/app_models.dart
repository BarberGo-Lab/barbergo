import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// الأدوار الأربعة المذكورة في وثيقة تحليل النظام.
enum UserRole {
  customer('عميل', 'Customer', Icons.person_outline_rounded),
  barber('حلاق', 'Barber', Icons.content_cut_rounded),
  salonOwner('صاحب صالون', 'Salon Owner', Icons.storefront_outlined),
  superAdmin(
    'مدير المنصة',
    'Super Admin',
    Icons.admin_panel_settings_outlined,
  );

  const UserRole(this.labelAr, this.labelEn, this.icon);
  final String labelAr;
  final String labelEn;
  final IconData icon;
}

/// حالة الواجهة العالمية داخل أداة معاينة الشاشات.
enum UiPreviewState {
  normal('عادي', Icons.check_circle_outline),
  loading('تحميل', Icons.hourglass_top_rounded),
  empty('فارغ', Icons.inbox_outlined),
  error('خطأ', Icons.error_outline_rounded),
  offline('أوفلاين', Icons.wifi_off_rounded);

  const UiPreviewState(this.labelAr, this.icon);
  final String labelAr;
  final IconData icon;
}

/// دورة حياة الحجز الكاملة (8 حالات التحليل + في الطريق للخدمة المنزلية).
enum BookingStatus {
  hold('قفل مؤقت', AppColors.statusHold, Icons.lock_clock_outlined),
  pending('قيد الانتظار', AppColors.statusPending, Icons.schedule_rounded),
  confirmed('مؤكد', AppColors.statusConfirmed, Icons.verified_outlined),
  onTheWay('في الطريق', AppColors.statusOnTheWay, Icons.directions_car_outlined),
  checkedIn('في الطابور', AppColors.statusCheckedIn, Icons.how_to_reg_rounded),
  inProgress('قيد التنفيذ', AppColors.statusInProgress, Icons.content_cut_rounded),
  completed('مكتمل', AppColors.statusCompleted, Icons.task_alt_rounded),
  cancelled('ملغى', AppColors.statusCancelled, Icons.cancel_outlined),
  noShow('لم يحضر', AppColors.statusNoShow, Icons.person_off_outlined);

  const BookingStatus(this.labelAr, this.color, this.icon);
  final String labelAr;
  final Color color;
  final IconData icon;

  bool get isUpcoming =>
      this == hold ||
      this == pending ||
      this == confirmed ||
      this == onTheWay ||
      this == checkedIn ||
      this == inProgress;

  bool get isActiveQueue =>
      this == confirmed || this == checkedIn || this == inProgress;

  bool get isTerminal => this == completed || this == cancelled || this == noShow;
}

enum ServiceType {
  inSalon('في الصالون', Icons.store_mall_directory_outlined),
  homeService('خدمة منزلية', Icons.home_work_outlined);

  const ServiceType(this.labelAr, this.icon);
  final String labelAr;
  final IconData icon;
}

enum PaymentMethod {
  cash('نقدي بالصالون', Icons.payments_outlined),
  card('بطاقة بنكية', Icons.credit_card_rounded),
  wallet('محفظة إلكترونية', Icons.account_balance_wallet_outlined),
  deposit('عربون إلكتروني (25%)', Icons.shield_outlined);

  const PaymentMethod(this.labelAr, this.icon);
  final String labelAr;
  final IconData icon;
}

enum SubscriptionStatus {
  active('نشط', AppColors.success),
  expired('منتهي', AppColors.error),
  suspended('موقوف', AppColors.warning);

  const SubscriptionStatus(this.labelAr, this.color);
  final String labelAr;
  final Color color;
}

enum ApprovalStatus {
  pending('قيد المراجعة', AppColors.warning),
  approved('معتمد', AppColors.success),
  rejected('مرفوض', AppColors.error);

  const ApprovalStatus(this.labelAr, this.color);
  final String labelAr;
  final Color color;
}

enum ComplaintStatus {
  open('مفتوحة', AppColors.error),
  inReview('قيد المراجعة', AppColors.warning),
  resolved('تم الحل', AppColors.success);

  const ComplaintStatus(this.labelAr, this.color);
  final String labelAr;
  final Color color;
}

enum VerificationDocStatus {
  verified('موثّق', AppColors.success),
  pending('بانتظار المراجعة', AppColors.warning),
  missing('مطلوب رفع الملف', AppColors.error);

  const VerificationDocStatus(this.labelAr, this.color);
  final String labelAr;
  final Color color;
}

enum SlotStatus {
  available('متاح'),
  peak('ذروة'),
  booked('محجوز'),
  breakTime('استراحة'),
  insufficientDuration('غير كافٍ للمدة');

  const SlotStatus(this.labelAr);
  final String labelAr;

  bool get isSelectable => this == available || this == peak;
}

class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.district,
    required this.formattedAddress,
    required this.lat,
    required this.lng,
    this.notes = '',
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String district;
  final String formattedAddress;
  final double lat;
  final double lng;
  final String notes;
  final bool isDefault;

  SavedAddress copyWith({
    String? label,
    String? district,
    String? formattedAddress,
    double? lat,
    double? lng,
    String? notes,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id,
      label: label ?? this.label,
      district: district ?? this.district,
      formattedAddress: formattedAddress ?? this.formattedAddress,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      notes: notes ?? this.notes,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    required this.paletteIndex,
    this.noShowCount = 0,
    this.loyaltyPoints = 420,
    this.walletBalance = 350,
    this.favoriteSalonIds = const <String>[],
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final UserRole role;
  final int paletteIndex;
  final int noShowCount;
  final int loyaltyPoints;
  final double walletBalance;
  final List<String> favoriteSalonIds;

  AppUser copyWith({
    String? name,
    String? phone,
    String? email,
    UserRole? role,
    int? paletteIndex,
    int? noShowCount,
    int? loyaltyPoints,
    double? walletBalance,
    List<String>? favoriteSalonIds,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      paletteIndex: paletteIndex ?? this.paletteIndex,
      noShowCount: noShowCount ?? this.noShowCount,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      walletBalance: walletBalance ?? this.walletBalance,
      favoriteSalonIds: favoriteSalonIds ?? this.favoriteSalonIds,
    );
  }
}

class SalonBranch {
  const SalonBranch({
    required this.id,
    required this.salonId,
    required this.name,
    required this.district,
    required this.address,
    required this.phone,
    required this.workingHours,
    required this.isOpenNow,
    required this.chairsCount,
  });

  final String id;
  final String salonId;
  final String name;
  final String district;
  final String address;
  final String phone;
  final String workingHours;
  final bool isOpenNow;
  final int chairsCount;

  SalonBranch copyWith({
    String? name,
    String? district,
    String? address,
    String? phone,
    String? workingHours,
    bool? isOpenNow,
    int? chairsCount,
  }) {
    return SalonBranch(
      id: id,
      salonId: salonId,
      name: name ?? this.name,
      district: district ?? this.district,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      workingHours: workingHours ?? this.workingHours,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      chairsCount: chairsCount ?? this.chairsCount,
    );
  }
}

class Salon {
  const Salon({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.district,
    required this.address,
    required this.phone,
    required this.lat,
    required this.lng,
    required this.mapX,
    required this.mapY,
    required this.distanceKm,
    required this.avgRating,
    required this.reviewsCount,
    required this.subscriptionStatus,
    required this.approvalStatus,
    required this.isOpenNow,
    required this.availableToday,
    required this.supportsHomeService,
    required this.startingPrice,
    required this.workingHours,
    required this.categories,
    required this.paletteIndex,
    required this.galleryTitles,
    this.subscriptionPlan = 'باقة برو الشهرية',
    this.subscriptionEndsAt,
    this.queueWaitMinutes = 15,
    this.isFeatured = false,
  });

  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String district;
  final String address;
  final String phone;
  final double lat;
  final double lng;
  final double mapX; // 0..1 للخريطة المحاكاة
  final double mapY; // 0..1 للخريطة المحاكاة
  final double distanceKm;
  final double avgRating;
  final int reviewsCount;
  final SubscriptionStatus subscriptionStatus;
  final ApprovalStatus approvalStatus;
  final bool isOpenNow;
  final bool availableToday;
  final bool supportsHomeService;
  final int startingPrice;
  final String workingHours;
  final List<String> categories;
  final int paletteIndex;
  final List<String> galleryTitles;
  final String subscriptionPlan;
  final DateTime? subscriptionEndsAt;
  final int queueWaitMinutes;
  final bool isFeatured;

  bool get isVisibleInSearch =>
      subscriptionStatus == SubscriptionStatus.active &&
      approvalStatus == ApprovalStatus.approved;

  Salon copyWith({
    String? name,
    String? description,
    String? district,
    String? address,
    String? phone,
    double? avgRating,
    int? reviewsCount,
    SubscriptionStatus? subscriptionStatus,
    ApprovalStatus? approvalStatus,
    bool? isOpenNow,
    bool? availableToday,
    bool? supportsHomeService,
    String? workingHours,
    String? subscriptionPlan,
    DateTime? subscriptionEndsAt,
    int? queueWaitMinutes,
  }) {
    return Salon(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      district: district ?? this.district,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      lat: lat,
      lng: lng,
      mapX: mapX,
      mapY: mapY,
      distanceKm: distanceKm,
      avgRating: avgRating ?? this.avgRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      availableToday: availableToday ?? this.availableToday,
      supportsHomeService: supportsHomeService ?? this.supportsHomeService,
      startingPrice: startingPrice,
      workingHours: workingHours ?? this.workingHours,
      categories: categories,
      paletteIndex: paletteIndex,
      galleryTitles: galleryTitles,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionEndsAt: subscriptionEndsAt ?? this.subscriptionEndsAt,
      queueWaitMinutes: queueWaitMinutes ?? this.queueWaitMinutes,
      isFeatured: isFeatured,
    );
  }
}

class BarberDaySchedule {
  const BarberDaySchedule({
    required this.dayName,
    required this.isWorking,
    required this.startHour,
    required this.endHour,
    this.breakStart = '16:00',
    this.breakEnd = '16:30',
  });

  final String dayName;
  final bool isWorking;
  final String startHour;
  final String endHour;
  final String breakStart;
  final String breakEnd;

  BarberDaySchedule copyWith({
    bool? isWorking,
    String? startHour,
    String? endHour,
    String? breakStart,
    String? breakEnd,
  }) {
    return BarberDaySchedule(
      dayName: dayName,
      isWorking: isWorking ?? this.isWorking,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      breakStart: breakStart ?? this.breakStart,
      breakEnd: breakEnd ?? this.breakEnd,
    );
  }
}

class PortfolioItem {
  const PortfolioItem({
    required this.id,
    required this.title,
    required this.category,
    required this.paletteIndex,
    required this.icon,
    required this.likes,
  });

  final String id;
  final String title;
  final String category;
  final int paletteIndex;
  final IconData icon;
  final int likes;
}

class Barber {
  const Barber({
    required this.id,
    required this.salonId,
    required this.name,
    required this.specialty,
    required this.bio,
    required this.yearsExperience,
    required this.avgRating,
    required this.reviewsCount,
    required this.isAvailable,
    required this.isActive,
    required this.commissionPercent,
    required this.paletteIndex,
    required this.nextAvailableLabel,
    required this.portfolio,
    required this.schedule,
    this.vacationDates = const <String>[],
    this.isVerified = true,
  });

  final String id;
  final String salonId;
  final String name;
  final String specialty;
  final String bio;
  final int yearsExperience;
  final double avgRating;
  final int reviewsCount;
  final bool isAvailable;
  final bool isActive;
  final int commissionPercent;
  final int paletteIndex;
  final String nextAvailableLabel;
  final List<PortfolioItem> portfolio;
  final List<BarberDaySchedule> schedule;
  final List<String> vacationDates;
  final bool isVerified;

  Barber copyWith({
    String? name,
    String? specialty,
    String? bio,
    int? yearsExperience,
    double? avgRating,
    int? reviewsCount,
    bool? isAvailable,
    bool? isActive,
    int? commissionPercent,
    String? nextAvailableLabel,
    List<PortfolioItem>? portfolio,
    List<BarberDaySchedule>? schedule,
    List<String>? vacationDates,
    bool? isVerified,
  }) {
    return Barber(
      id: id,
      salonId: salonId,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      bio: bio ?? this.bio,
      yearsExperience: yearsExperience ?? this.yearsExperience,
      avgRating: avgRating ?? this.avgRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      isAvailable: isAvailable ?? this.isAvailable,
      isActive: isActive ?? this.isActive,
      commissionPercent: commissionPercent ?? this.commissionPercent,
      paletteIndex: paletteIndex,
      nextAvailableLabel: nextAvailableLabel ?? this.nextAvailableLabel,
      portfolio: portfolio ?? this.portfolio,
      schedule: schedule ?? this.schedule,
      vacationDates: vacationDates ?? this.vacationDates,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

class BarberService {
  const BarberService({
    required this.id,
    required this.salonId,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.durationMinutes,
    this.isActive = true,
    this.icon = Icons.content_cut_rounded,
  });

  final String id;
  final String salonId;
  final String name;
  final String description;
  final String category;
  final int price;
  final int durationMinutes;
  final bool isActive;
  final IconData icon;

  BarberService copyWith({
    String? name,
    String? description,
    String? category,
    int? price,
    int? durationMinutes,
    bool? isActive,
    IconData? icon,
  }) {
    return BarberService(
      id: id,
      salonId: salonId,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isActive: isActive ?? this.isActive,
      icon: icon ?? this.icon,
    );
  }
}

class CatalogStyle {
  const CatalogStyle({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.tags,
    required this.recommendedDurationMin,
    required this.suitableFaces,
    required this.suitableHairTypes,
    required this.paletteIndex,
    required this.icon,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final List<String> tags;
  final int recommendedDurationMin;
  final List<String> suitableFaces;
  final List<String> suitableHairTypes;
  final int paletteIndex;
  final IconData icon;

  CatalogStyle copyWith({
    String? title,
    String? category,
    String? description,
    List<String>? tags,
    int? recommendedDurationMin,
  }) {
    return CatalogStyle(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      recommendedDurationMin:
          recommendedDurationMin ?? this.recommendedDurationMin,
      suitableFaces: suitableFaces,
      suitableHairTypes: suitableHairTypes,
      paletteIndex: paletteIndex,
      icon: icon,
    );
  }
}

class TimeSlotInfo {
  const TimeSlotInfo({
    required this.startTime,
    required this.status,
    required this.freeGapMinutes,
    this.reason,
  });

  final DateTime startTime;
  final SlotStatus status;
  final int freeGapMinutes;
  final String? reason;
}

class Booking {
  const Booking({
    required this.id,
    required this.code,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.salonId,
    required this.barberId,
    required this.serviceIds,
    required this.serviceType,
    required this.startTime,
    required this.endTime,
    required this.subtotalPrice,
    required this.discountAmount,
    required this.totalPrice,
    required this.totalDurationMin,
    required this.status,
    required this.paymentMethod,
    this.couponCode,
    this.homeAddress,
    this.catalogStyleId,
    this.referenceImageLabel,
    this.referenceCompressedKb,
    this.notes,
    this.estimatedDelayMin = 0,
    this.queuePosition = 1,
    this.cancelReason,
    this.isReviewed = false,
    this.isFastestSlot = false,
    this.createdAt,
  });

  final String id;
  final String code;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String salonId;
  final String barberId;
  final List<String> serviceIds;
  final ServiceType serviceType;
  final DateTime startTime;
  final DateTime endTime;
  final int subtotalPrice;
  final int discountAmount;
  final int totalPrice;
  final int totalDurationMin;
  final BookingStatus status;
  final PaymentMethod paymentMethod;
  final String? couponCode;
  final String? homeAddress;
  final String? catalogStyleId;
  final String? referenceImageLabel;
  final int? referenceCompressedKb;
  final String? notes;
  final int estimatedDelayMin;
  final int queuePosition;
  final String? cancelReason;
  final bool isReviewed;
  final bool isFastestSlot;
  final DateTime? createdAt;

  DateTime get effectiveStartTime =>
      startTime.add(Duration(minutes: estimatedDelayMin));

  Booking copyWith({
    String? barberId,
    DateTime? startTime,
    DateTime? endTime,
    BookingStatus? status,
    int? estimatedDelayMin,
    int? queuePosition,
    String? cancelReason,
    bool? isReviewed,
    String? notes,
  }) {
    return Booking(
      id: id,
      code: code,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      salonId: salonId,
      barberId: barberId ?? this.barberId,
      serviceIds: serviceIds,
      serviceType: serviceType,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      subtotalPrice: subtotalPrice,
      discountAmount: discountAmount,
      totalPrice: totalPrice,
      totalDurationMin: totalDurationMin,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      couponCode: couponCode,
      homeAddress: homeAddress,
      catalogStyleId: catalogStyleId,
      referenceImageLabel: referenceImageLabel,
      referenceCompressedKb: referenceCompressedKb,
      notes: notes ?? this.notes,
      estimatedDelayMin: estimatedDelayMin ?? this.estimatedDelayMin,
      queuePosition: queuePosition ?? this.queuePosition,
      cancelReason: cancelReason ?? this.cancelReason,
      isReviewed: isReviewed ?? this.isReviewed,
      isFastestSlot: isFastestSlot,
      createdAt: createdAt,
    );
  }
}

class BookingDraft {
  const BookingDraft({
    this.salonId,
    this.serviceIds = const <String>[],
    this.barberId,
    this.isFastestSlot = false,
    this.serviceType = ServiceType.inSalon,
    this.selectedAddressId,
    this.selectedStartTime,
    this.holdExpiresAt,
    this.catalogStyleId,
    this.referenceImageLabel,
    this.referenceCompressedKb,
    this.notes = '',
    this.couponCode,
    this.paymentMethod = PaymentMethod.cash,
  });

  final String? salonId;
  final List<String> serviceIds;
  final String? barberId;
  final bool isFastestSlot;
  final ServiceType serviceType;
  final String? selectedAddressId;
  final DateTime? selectedStartTime;
  final DateTime? holdExpiresAt;
  final String? catalogStyleId;
  final String? referenceImageLabel;
  final int? referenceCompressedKb;
  final String notes;
  final String? couponCode;
  final PaymentMethod paymentMethod;

  BookingDraft copyWith({
    String? salonId,
    List<String>? serviceIds,
    String? barberId,
    bool clearBarber = false,
    bool? isFastestSlot,
    ServiceType? serviceType,
    String? selectedAddressId,
    DateTime? selectedStartTime,
    bool clearStartTime = false,
    DateTime? holdExpiresAt,
    bool clearHold = false,
    String? catalogStyleId,
    bool clearCatalogStyle = false,
    String? referenceImageLabel,
    bool clearReferenceImage = false,
    int? referenceCompressedKb,
    String? notes,
    String? couponCode,
    bool clearCoupon = false,
    PaymentMethod? paymentMethod,
  }) {
    return BookingDraft(
      salonId: salonId ?? this.salonId,
      serviceIds: serviceIds ?? this.serviceIds,
      barberId: clearBarber ? null : (barberId ?? this.barberId),
      isFastestSlot: isFastestSlot ?? this.isFastestSlot,
      serviceType: serviceType ?? this.serviceType,
      selectedAddressId: selectedAddressId ?? this.selectedAddressId,
      selectedStartTime: clearStartTime
          ? null
          : (selectedStartTime ?? this.selectedStartTime),
      holdExpiresAt:
          clearHold ? null : (holdExpiresAt ?? this.holdExpiresAt),
      catalogStyleId: clearCatalogStyle
          ? null
          : (catalogStyleId ?? this.catalogStyleId),
      referenceImageLabel: clearReferenceImage
          ? null
          : (referenceImageLabel ?? this.referenceImageLabel),
      referenceCompressedKb: clearReferenceImage
          ? null
          : (referenceCompressedKb ?? this.referenceCompressedKb),
      notes: notes ?? this.notes,
      couponCode: clearCoupon ? null : (couponCode ?? this.couponCode),
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

class Review {
  const Review({
    required this.id,
    required this.bookingId,
    required this.customerName,
    required this.salonId,
    required this.barberId,
    required this.salonRating,
    required this.barberRating,
    required this.comment,
    required this.createdAt,
    this.tags = const <String>[],
    this.ownerReply,
  });

  final String id;
  final String bookingId;
  final String customerName;
  final String salonId;
  final String barberId;
  final int salonRating;
  final int barberRating;
  final String comment;
  final DateTime createdAt;
  final List<String> tags;
  final String? ownerReply;

  Review copyWith({String? ownerReply}) {
    return Review(
      id: id,
      bookingId: bookingId,
      customerName: customerName,
      salonId: salonId,
      barberId: barberId,
      salonRating: salonRating,
      barberRating: barberRating,
      comment: comment,
      createdAt: createdAt,
      tags: tags,
      ownerReply: ownerReply ?? this.ownerReply,
    );
  }
}

class PromoOffer {
  const PromoOffer({
    required this.id,
    required this.salonId,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.couponCode,
    required this.paletteIndex,
    required this.validUntilLabel,
    this.isActive = true,
  });

  final String id;
  final String salonId;
  final String title;
  final String subtitle;
  final String badge;
  final String couponCode;
  final int paletteIndex;
  final String validUntilLabel;
  final bool isActive;

  PromoOffer copyWith({
    String? title,
    String? subtitle,
    String? badge,
    String? couponCode,
    bool? isActive,
  }) {
    return PromoOffer(
      id: id,
      salonId: salonId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      badge: badge ?? this.badge,
      couponCode: couponCode ?? this.couponCode,
      paletteIndex: paletteIndex,
      validUntilLabel: validUntilLabel,
      isActive: isActive ?? this.isActive,
    );
  }
}

class Coupon {
  const Coupon({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.isPercent,
    required this.value,
    required this.minOrder,
    required this.expiryLabel,
    this.isActive = true,
  });

  final String id;
  final String code;
  final String title;
  final String description;
  final bool isPercent;
  final int value;
  final int minOrder;
  final String expiryLabel;
  final bool isActive;

  int calculateDiscount(int subtotal) {
    if (!isActive || subtotal < minOrder) return 0;
    if (isPercent) return (subtotal * value / 100).round();
    return value > subtotal ? subtotal : value;
  }

  Coupon copyWith({bool? isActive, int? value, String? title}) {
    return Coupon(
      id: id,
      code: code,
      title: title ?? this.title,
      description: description,
      isPercent: isPercent,
      value: value ?? this.value,
      minOrder: minOrder,
      expiryLabel: expiryLabel,
      isActive: isActive ?? this.isActive,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.icon,
    required this.accentColor,
    this.isRead = false,
    this.bookingId,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final IconData icon;
  final Color accentColor;
  final bool isRead;
  final String? bookingId;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      icon: icon,
      accentColor: accentColor,
      isRead: isRead ?? this.isRead,
      bookingId: bookingId,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final UserRole senderRole;
  final String senderName;
  final String text;
  final DateTime sentAt;
}

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
    required this.date,
  });

  final String id;
  final String title;
  final String subtitle;
  final int amount;
  final bool isCredit;
  final DateTime date;
}

class SavedPaymentCard {
  const SavedPaymentCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.holderName,
    required this.expiry,
    this.isDefault = false,
  });

  final String id;
  final String brand;
  final String last4;
  final String holderName;
  final String expiry;
  final bool isDefault;
}

class WithdrawalRecord {
  const WithdrawalRecord({
    required this.id,
    required this.amount,
    required this.method,
    required this.statusLabel,
    required this.date,
  });

  final String id;
  final int amount;
  final String method;
  final String statusLabel;
  final DateTime date;
}

class VerificationDoc {
  const VerificationDoc({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    this.fileName,
  });

  final String id;
  final String title;
  final String subtitle;
  final VerificationDocStatus status;
  final String? fileName;

  VerificationDoc copyWith({VerificationDocStatus? status, String? fileName}) {
    return VerificationDoc(
      id: id,
      title: title,
      subtitle: subtitle,
      status: status ?? this.status,
      fileName: fileName ?? this.fileName,
    );
  }
}

class ComplaintTicket {
  const ComplaintTicket({
    required this.id,
    required this.subject,
    required this.message,
    required this.customerName,
    required this.salonName,
    required this.status,
    required this.createdAt,
    this.resolutionNote,
  });

  final String id;
  final String subject;
  final String message;
  final String customerName;
  final String salonName;
  final ComplaintStatus status;
  final DateTime createdAt;
  final String? resolutionNote;

  ComplaintTicket copyWith({ComplaintStatus? status, String? resolutionNote}) {
    return ComplaintTicket(
      id: id,
      subject: subject,
      message: message,
      customerName: customerName,
      salonName: salonName,
      status: status ?? this.status,
      createdAt: createdAt,
      resolutionNote: resolutionNote ?? this.resolutionNote,
    );
  }
}

class WaitlistEntry {
  const WaitlistEntry({
    required this.id,
    required this.salonId,
    required this.barberId,
    required this.preferredWindow,
    required this.createdAt,
  });

  final String id;
  final String salonId;
  final String barberId;
  final String preferredWindow;
  final DateTime createdAt;
}

class SearchFilter {
  const SearchFilter({
    this.query = '',
    this.category = 'الكل',
    this.sortBy = 'الأقرب',
    this.minRating = 0,
    this.maxPrice = 600,
    this.maxDistanceKm = 15,
    this.availableTodayOnly = false,
    this.openNowOnly = false,
    this.homeServiceOnly = false,
  });

  final String query;
  final String category;
  final String sortBy; // الأقرب، الأعلى تقييماً، الأقل سعراً
  final double minRating;
  final double maxPrice;
  final double maxDistanceKm;
  final bool availableTodayOnly;
  final bool openNowOnly;
  final bool homeServiceOnly;

  int get activeCount {
    int c = 0;
    if (category != 'الكل') c++;
    if (minRating > 0) c++;
    if (maxPrice < 600) c++;
    if (maxDistanceKm < 15) c++;
    if (availableTodayOnly) c++;
    if (openNowOnly) c++;
    if (homeServiceOnly) c++;
    return c;
  }

  SearchFilter copyWith({
    String? query,
    String? category,
    String? sortBy,
    double? minRating,
    double? maxPrice,
    double? maxDistanceKm,
    bool? availableTodayOnly,
    bool? openNowOnly,
    bool? homeServiceOnly,
  }) {
    return SearchFilter(
      query: query ?? this.query,
      category: category ?? this.category,
      sortBy: sortBy ?? this.sortBy,
      minRating: minRating ?? this.minRating,
      maxPrice: maxPrice ?? this.maxPrice,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      availableTodayOnly: availableTodayOnly ?? this.availableTodayOnly,
      openNowOnly: openNowOnly ?? this.openNowOnly,
      homeServiceOnly: homeServiceOnly ?? this.homeServiceOnly,
    );
  }
}
