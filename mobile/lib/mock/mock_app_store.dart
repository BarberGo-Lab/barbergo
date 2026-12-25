import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_colors.dart';
import 'models/app_models.dart';
import 'seed_data.dart';

/// محاكي الحالة المركزي لجميع شاشات BarberGo في الذاكرة (بدون Backend).
class MockAppStore extends ChangeNotifier {
  MockAppStore() {
    _loadSeed();
  }

  ThemeMode _themeMode = ThemeMode.light;
  UserRole _currentRole = UserRole.customer;
  UiPreviewState _previewState = UiPreviewState.normal;
  bool _isLoggedIn = false;
  bool _locationGranted = false;
  String _selectedLanguage = 'العربية (مصر)';
  bool _notifyBookings = true;
  bool _notifyQueue = true;
  bool _notifyOffers = false;

  late AppUser _customer;
  late List<SavedAddress> _addresses;
  late List<Salon> _salons;
  late List<SalonBranch> _branches;
  late List<Barber> _barbers;
  late List<BarberService> _services;
  late List<CatalogStyle> _catalogStyles;
  late List<Booking> _bookings;
  late List<Review> _reviews;
  late List<PromoOffer> _offers;
  late List<Coupon> _coupons;
  late List<AppNotification> _notifications;
  late List<ChatMessage> _chatMessages;
  late List<WalletTransaction> _walletTransactions;
  late List<SavedPaymentCard> _paymentCards;
  late List<WithdrawalRecord> _withdrawals;
  late List<VerificationDoc> _verificationDocs;
  late List<ComplaintTicket> _complaints;
  late List<WaitlistEntry> _waitlist;

  SearchFilter _searchFilter = const SearchFilter();
  BookingDraft _draft = const BookingDraft();
  String? _lastCreatedBookingId;
  int _idCounter = 500;
  final List<Timer> _timers = <Timer>[];

  String _nextId(String prefix) => '${prefix}_${_idCounter++}';

  void _loadSeed() {
    _cancelTimers();
    _customer = SeedData.customer();
    _addresses = SeedData.addresses();
    _salons = SeedData.salons();
    _branches = SeedData.branches();
    _barbers = SeedData.barbers();
    _services = SeedData.services();
    _catalogStyles = SeedData.catalogStyles();
    _bookings = SeedData.bookings();
    _reviews = SeedData.reviews();
    _offers = SeedData.offers();
    _coupons = SeedData.coupons();
    _notifications = SeedData.notifications();
    _chatMessages = SeedData.chatMessages();
    _walletTransactions = SeedData.walletTransactions();
    _paymentCards = SeedData.paymentCards();
    _withdrawals = SeedData.withdrawals();
    _verificationDocs = SeedData.verificationDocs();
    _complaints = SeedData.complaints();
    _waitlist = SeedData.waitlist();
    _searchFilter = const SearchFilter();
    _draft = BookingDraft(
      salonId: 's_1',
      serviceIds: const <String>['srv_1'],
      selectedAddressId: _addresses.first.id,
    );
    _lastCreatedBookingId = null;
  }

  void _cancelTimers() {
    for (final Timer t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  void resetMockData() {
    _previewState = UiPreviewState.normal;
    _loadSeed();
    notifyListeners();
  }

  // -------------------- Getters عامة --------------------
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  UserRole get currentRole => _currentRole;
  UiPreviewState get previewState => _previewState;
  bool get isLoggedIn => _isLoggedIn;
  bool get locationGranted => _locationGranted;
  String get selectedLanguage => _selectedLanguage;
  bool get notifyBookings => _notifyBookings;
  bool get notifyQueue => _notifyQueue;
  bool get notifyOffers => _notifyOffers;

  AppUser get customer => _customer;
  List<SavedAddress> get addresses => List<SavedAddress>.unmodifiable(_addresses);
  SavedAddress get defaultAddress => _addresses.firstWhere(
        (SavedAddress a) => a.isDefault,
        orElse: () => _addresses.first,
      );
  List<Salon> get allSalons => List<Salon>.unmodifiable(_salons);
  List<Salon> get searchableSalons =>
      _salons.where((Salon s) => s.isVisibleInSearch).toList();
  List<SalonBranch> get branches => List<SalonBranch>.unmodifiable(_branches);
  List<Barber> get allBarbers => List<Barber>.unmodifiable(_barbers);
  List<BarberService> get allServices => List<BarberService>.unmodifiable(_services);
  List<CatalogStyle> get catalogStyles =>
      List<CatalogStyle>.unmodifiable(_catalogStyles);
  List<Booking> get allBookings => List<Booking>.unmodifiable(_bookings);
  List<Review> get allReviews => List<Review>.unmodifiable(_reviews);
  List<PromoOffer> get allOffers => List<PromoOffer>.unmodifiable(_offers);
  List<Coupon> get allCoupons => List<Coupon>.unmodifiable(_coupons);
  List<AppNotification> get notifications =>
      List<AppNotification>.unmodifiable(_notifications);
  int get unreadNotificationsCount =>
      _notifications.where((AppNotification n) => !n.isRead).length;
  List<ChatMessage> get chatMessages =>
      List<ChatMessage>.unmodifiable(_chatMessages);
  List<WalletTransaction> get walletTransactions =>
      List<WalletTransaction>.unmodifiable(_walletTransactions);
  List<SavedPaymentCard> get paymentCards =>
      List<SavedPaymentCard>.unmodifiable(_paymentCards);
  List<WithdrawalRecord> get withdrawals =>
      List<WithdrawalRecord>.unmodifiable(_withdrawals);
  List<VerificationDoc> get verificationDocs =>
      List<VerificationDoc>.unmodifiable(_verificationDocs);
  List<ComplaintTicket> get complaints =>
      List<ComplaintTicket>.unmodifiable(_complaints);
  List<WaitlistEntry> get waitlist => List<WaitlistEntry>.unmodifiable(_waitlist);

  SearchFilter get searchFilter => _searchFilter;
  BookingDraft get draft => _draft;
  String? get lastCreatedBookingId => _lastCreatedBookingId;

  bool get isCustomerRestrictedByNoShow =>
      _customer.noShowCount >= AppConfig.maxNoShowsBeforeRestriction;

  Barber get activeBarber => barberById(SeedData.activeBarberId)!;
  Salon get ownerSalon => salonById(SeedData.ownerSalonId)!;

  Salon? salonById(String? id) {
    if (id == null) return null;
    for (final Salon s in _salons) {
      if (s.id == id) return s;
    }
    return null;
  }

  Barber? barberById(String? id) {
    if (id == null) return null;
    for (final Barber b in _barbers) {
      if (b.id == id) return b;
    }
    return null;
  }

  BarberService? serviceById(String id) {
    for (final BarberService s in _services) {
      if (s.id == id) return s;
    }
    return null;
  }

  CatalogStyle? styleById(String? id) {
    if (id == null) return null;
    for (final CatalogStyle st in _catalogStyles) {
      if (st.id == id) return st;
    }
    return null;
  }

  Booking? bookingById(String? id) {
    if (id == null) return null;
    for (final Booking b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  List<Barber> barbersForSalon(String salonId) {
    final List<Barber> list =
        _barbers.where((Barber b) => b.salonId == salonId).toList();
    if (list.isNotEmpty) return list;
    // احتياطي للصالونات الإضافية في المعاينة
    return _barbers.take(2).toList();
  }

  List<BarberService> servicesForSalon(String salonId, {bool activeOnly = true}) {
    final List<BarberService> list = _services
        .where(
          (BarberService s) =>
              s.salonId == salonId && (!activeOnly || s.isActive),
        )
        .toList();
    if (list.isNotEmpty) return list;
    return _services.take(4).toList();
  }

  List<Review> reviewsForSalon(String salonId) =>
      _reviews.where((Review r) => r.salonId == salonId).toList();

  List<Review> reviewsForBarber(String barberId) =>
      _reviews.where((Review r) => r.barberId == barberId).toList();

  List<Booking> get customerBookings => _bookings
      .where((Booking b) => b.customerId == _customer.id)
      .toList()
    ..sort((Booking a, Booking b) => b.startTime.compareTo(a.startTime));

  Booking? get activeCustomerBooking {
    final List<Booking> upcoming = customerBookings
        .where((Booking b) => b.status.isUpcoming)
        .toList()
      ..sort((Booking a, Booking b) => a.startTime.compareTo(b.startTime));
    if (upcoming.isEmpty) return null;
    return upcoming.first;
  }

  Booking? get lastCompletedCustomerBooking {
    final List<Booking> done = customerBookings
        .where((Booking b) => b.status == BookingStatus.completed)
        .toList()
      ..sort((Booking a, Booking b) => b.startTime.compareTo(a.startTime));
    return done.isEmpty ? null : done.first;
  }

  List<Booking> bookingsForBarber(String barberId) => _bookings
      .where((Booking b) => b.barberId == barberId)
      .toList()
    ..sort((Booking a, Booking b) => a.startTime.compareTo(b.startTime));

  List<Booking> bookingsForSalon(String salonId) => _bookings
      .where((Booking b) => b.salonId == salonId)
      .toList()
    ..sort((Booking a, Booking b) => b.startTime.compareTo(a.startTime));

  // -------------------- الإعدادات والثيم والدور --------------------
  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setRole(UserRole role) {
    _currentRole = role;
    notifyListeners();
  }

  void setPreviewState(UiPreviewState state) {
    _previewState = state;
    notifyListeners();
  }

  void setLanguage(String lang) {
    _selectedLanguage = lang;
    notifyListeners();
  }

  void updateNotificationPrefs({
    bool? bookings,
    bool? queue,
    bool? offers,
  }) {
    _notifyBookings = bookings ?? _notifyBookings;
    _notifyQueue = queue ?? _notifyQueue;
    _notifyOffers = offers ?? _notifyOffers;
    notifyListeners();
  }

  void loginMock({String? name, String? phone, UserRole? role}) {
    _isLoggedIn = true;
    if (role != null) _currentRole = role;
    if (name != null && name.trim().isNotEmpty) {
      _customer = _customer.copyWith(name: name.trim());
    }
    if (phone != null && phone.trim().isNotEmpty) {
      _customer = _customer.copyWith(phone: phone.trim());
    }
    notifyListeners();
  }

  void logoutMock() {
    _isLoggedIn = false;
    notifyListeners();
  }

  void grantLocation({String? district}) {
    _locationGranted = true;
    if (district != null && district.isNotEmpty) {
      final int idx = _addresses.indexWhere(
        (SavedAddress a) => a.district == district,
      );
      if (idx != -1) {
        setDefaultAddress(_addresses[idx].id);
        return;
      }
    }
    notifyListeners();
  }

  bool verifyOtp(String code) => code.trim() == AppConfig.demoOtpCode;

  void updateCustomerProfile({
    required String name,
    required String phone,
    required String email,
  }) {
    _customer = _customer.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
    );
    notifyListeners();
  }

  void setCustomerNoShowCount(int count) {
    _customer = _customer.copyWith(noShowCount: count.clamp(0, 5));
    notifyListeners();
  }

  // -------------------- العناوين والمفضلة والبحث --------------------
  void setDefaultAddress(String addressId) {
    _addresses = _addresses
        .map((SavedAddress a) => a.copyWith(isDefault: a.id == addressId))
        .toList();
    notifyListeners();
  }

  void saveAddress(SavedAddress address, {bool isNew = false}) {
    if (isNew) {
      final SavedAddress item = SavedAddress(
        id: _nextId('addr'),
        label: address.label,
        district: address.district,
        formattedAddress: address.formattedAddress,
        lat: address.lat,
        lng: address.lng,
        notes: address.notes,
        isDefault: address.isDefault || _addresses.isEmpty,
      );
      _addresses = <SavedAddress>[
        if (item.isDefault)
          ..._addresses.map((SavedAddress a) => a.copyWith(isDefault: false))
        else
          ..._addresses,
        item,
      ];
    } else {
      _addresses = _addresses.map((SavedAddress a) {
        if (a.id == address.id) return address;
        if (address.isDefault) return a.copyWith(isDefault: false);
        return a;
      }).toList();
    }
    notifyListeners();
  }

  void deleteAddress(String addressId) {
    if (_addresses.length <= 1) return;
    _addresses = _addresses.where((SavedAddress a) => a.id != addressId).toList();
    if (!_addresses.any((SavedAddress a) => a.isDefault)) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
    notifyListeners();
  }

  bool isFavoriteSalon(String salonId) =>
      _customer.favoriteSalonIds.contains(salonId);

  void toggleFavoriteSalon(String salonId) {
    final List<String> favs = List<String>.from(_customer.favoriteSalonIds);
    if (favs.contains(salonId)) {
      favs.remove(salonId);
    } else {
      favs.add(salonId);
    }
    _customer = _customer.copyWith(favoriteSalonIds: favs);
    notifyListeners();
  }

  void updateSearchFilter(SearchFilter filter) {
    _searchFilter = filter;
    notifyListeners();
  }

  void resetSearchFilter() {
    _searchFilter = const SearchFilter();
    notifyListeners();
  }

  List<Salon> filteredSalons([SearchFilter? override]) {
    final SearchFilter f = override ?? _searchFilter;
    final String q = f.query.trim().toLowerCase();
    final List<Salon> list = searchableSalons.where((Salon s) {
      if (q.isNotEmpty) {
        final bool matches = s.name.toLowerCase().contains(q) ||
            s.district.toLowerCase().contains(q) ||
            s.address.toLowerCase().contains(q) ||
            s.categories.any((String c) => c.toLowerCase().contains(q));
        if (!matches) return false;
      }
      if (f.category != 'الكل' && !s.categories.contains(f.category)) {
        return false;
      }
      if (s.avgRating < f.minRating) return false;
      if (s.startingPrice > f.maxPrice) return false;
      if (s.distanceKm > f.maxDistanceKm) return false;
      if (f.availableTodayOnly && !s.availableToday) return false;
      if (f.openNowOnly && !s.isOpenNow) return false;
      if (f.homeServiceOnly && !s.supportsHomeService) return false;
      return true;
    }).toList();

    switch (f.sortBy) {
      case 'الأعلى تقييماً':
        list.sort((Salon a, Salon b) => b.avgRating.compareTo(a.avgRating));
      case 'الأقل سعراً':
        list.sort((Salon a, Salon b) => a.startingPrice.compareTo(b.startingPrice));
      default:
        list.sort((Salon a, Salon b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return list;
  }

  // -------------------- مسودة الحجز ومحرك المواعيد --------------------
  void startBooking({
    String? salonId,
    String? barberId,
    String? catalogStyleId,
    List<String>? serviceIds,
    String? notes,
  }) {
    final String resolvedSalonId = salonId ??
        (barberId != null ? barberById(barberId)?.salonId : null) ??
        searchableSalons.first.id;
    final List<BarberService> salonServices = servicesForSalon(resolvedSalonId);
    _draft = BookingDraft(
      salonId: resolvedSalonId,
      serviceIds: serviceIds ??
          (salonServices.isNotEmpty ? <String>[salonServices.first.id] : <String>[]),
      barberId: barberId,
      isFastestSlot: barberId == null,
      selectedAddressId: defaultAddress.id,
      catalogStyleId: catalogStyleId,
      notes: notes ?? '',
    );
    notifyListeners();
  }

  void rebookFromBooking(Booking source) {
    final Salon? salon = salonById(source.salonId);
    final String targetSalonId =
        (salon != null && salon.isVisibleInSearch) ? salon.id : searchableSalons.first.id;
    final bool sameSalon = targetSalonId == source.salonId;
    _draft = BookingDraft(
      salonId: targetSalonId,
      serviceIds: sameSalon
          ? List<String>.from(source.serviceIds)
          : <String>[servicesForSalon(targetSalonId).first.id],
      barberId: sameSalon ? source.barberId : null,
      isFastestSlot: !sameSalon,
      serviceType: source.serviceType,
      selectedAddressId: defaultAddress.id,
      catalogStyleId: source.catalogStyleId,
      referenceImageLabel: source.referenceImageLabel,
      referenceCompressedKb: source.referenceCompressedKb,
      notes: source.notes ?? '',
    );
    notifyListeners();
  }

  void updateDraft(BookingDraft next) {
    _draft = next;
    notifyListeners();
  }

  void toggleDraftService(String serviceId) {
    final List<String> ids = List<String>.from(_draft.serviceIds);
    if (ids.contains(serviceId)) {
      ids.remove(serviceId);
    } else {
      ids.add(serviceId);
    }
    _draft = _draft.copyWith(serviceIds: ids, clearStartTime: true, clearHold: true);
    notifyListeners();
  }

  int get draftDurationMin {
    int total = 0;
    for (final String id in _draft.serviceIds) {
      total += serviceById(id)?.durationMinutes ?? 0;
    }
    return total == 0 ? 30 : total;
  }

  int get draftServicesSubtotal {
    int total = 0;
    for (final String id in _draft.serviceIds) {
      total += serviceById(id)?.price ?? 0;
    }
    return total;
  }

  int get draftHomeFee =>
      _draft.serviceType == ServiceType.homeService ? AppConfig.homeServiceFee : 0;

  int get draftSubtotal => draftServicesSubtotal + draftHomeFee;

  Coupon? findCoupon(String? code) {
    if (code == null || code.trim().isEmpty) return null;
    final String upper = code.trim().toUpperCase();
    for (final Coupon c in _coupons) {
      if (c.code.toUpperCase() == upper) return c;
    }
    return null;
  }

  int get draftDiscount {
    final Coupon? c = findCoupon(_draft.couponCode);
    if (c == null) return 0;
    return c.calculateDiscount(draftSubtotal);
  }

  int get draftTotal => (draftSubtotal - draftDiscount).clamp(0, 100000);

  /// محرك المواعيد الديناميكي مع تطبيق قاعدة تناسب المدة (Duration Fit Rule).
  List<TimeSlotInfo> generateSlots({
    required DateTime date,
    required int requiredDurationMin,
    String? barberId,
    String? excludeBookingId,
  }) {
    final DateTime day = DateTime(date.year, date.month, date.day);
    final List<TimeSlotInfo> slots = <TimeSlotInfo>[];
    // فترات عمل من 10:00 ص إلى 9:30 م كل 30 دقيقة
    for (int minutes = 10 * 60; minutes <= 21 * 60 + 30; minutes += 30) {
      final int h = minutes ~/ 60;
      final int m = minutes % 60;
      final DateTime start = day.add(Duration(hours: h, minutes: m));
      // استراحة ثابتة 4:00 م - 4:30 م
      if (h == 16 && m == 0) {
        slots.add(
          TimeSlotInfo(
            startTime: start,
            status: SlotStatus.breakTime,
            freeGapMinutes: 0,
            reason: 'فترة راحة الحلاق',
          ),
        );
        continue;
      }
      // حساب الفراغ المتاح أمام هذا الموعد (لمحاكاة الحجوزات السابقة)
      final int freeGap = _computeFreeGapMinutes(
        start: start,
        barberId: barberId,
        excludeBookingId: excludeBookingId,
      );
      if (freeGap <= 0) {
        slots.add(
          TimeSlotInfo(
            startTime: start,
            status: SlotStatus.booked,
            freeGapMinutes: 0,
            reason: 'محجوز مسبقاً',
          ),
        );
      } else if (freeGap < requiredDurationMin) {
        slots.add(
          TimeSlotInfo(
            startTime: start,
            status: SlotStatus.insufficientDuration,
            freeGapMinutes: freeGap,
            reason: 'الفراغ $freeGap د فقط (المطلوب $requiredDurationMin د)',
          ),
        );
      } else if (h >= 18 && h <= 20) {
        slots.add(
          TimeSlotInfo(
            startTime: start,
            status: SlotStatus.peak,
            freeGapMinutes: freeGap,
          ),
        );
      } else {
        slots.add(
          TimeSlotInfo(
            startTime: start,
            status: SlotStatus.available,
            freeGapMinutes: freeGap,
          ),
        );
      }
    }
    return slots;
  }

  int _computeFreeGapMinutes({
    required DateTime start,
    String? barberId,
    String? excludeBookingId,
  }) {
    final DateTime closeTime =
        DateTime(start.year, start.month, start.day, 22, 0);
    int gap = closeTime.difference(start).inMinutes;
    // استراحة 16:00
    final DateTime breakStart =
        DateTime(start.year, start.month, start.day, 16, 0);
    if (start.isBefore(breakStart)) {
      final int toBreak = breakStart.difference(start).inMinutes;
      if (toBreak < gap) gap = toBreak;
    }
    // حجوزات وهمية ثابتة لتوضيح المحجوز وقاعدة تناسب المدة (مثلاً 12:30 محجوز -> 12:00 فراغه 30 د فقط!)
    final List<int> busyHours = <int>[12 * 60 + 30, 14 * 60, 19 * 60];
    for (final int busyMin in busyHours) {
      final DateTime bStart =
          DateTime(start.year, start.month, start.day).add(Duration(minutes: busyMin));
      final DateTime bEnd = bStart.add(const Duration(minutes: 30));
      if (!start.isBefore(bStart) && start.isBefore(bEnd)) return 0;
      if (start.isBefore(bStart)) {
        final int diff = bStart.difference(start).inMinutes;
        if (diff < gap) gap = diff;
      }
    }
    // الحجوزات الفعلية في الذاكرة
    for (final Booking b in _bookings) {
      if (b.id == excludeBookingId) continue;
      if (b.status == BookingStatus.cancelled || b.status == BookingStatus.noShow) {
        continue;
      }
      if (barberId != null && b.barberId != barberId) continue;
      if (!start.isBefore(b.startTime) && start.isBefore(b.endTime)) return 0;
      if (start.isBefore(b.startTime) &&
          b.startTime.year == start.year &&
          b.startTime.month == start.month &&
          b.startTime.day == start.day) {
        final int diff = b.startTime.difference(start).inMinutes;
        if (diff < gap) gap = diff;
      }
    }
    return gap;
  }

  void lockDraftSlot(DateTime startTime) {
    _draft = _draft.copyWith(
      selectedStartTime: startTime,
      holdExpiresAt:
          DateTime.now().add(const Duration(seconds: AppConfig.bookingHoldSeconds)),
    );
    notifyListeners();
  }

  void expireDraftHold() {
    _draft = _draft.copyWith(
      holdExpiresAt: DateTime.now().subtract(const Duration(seconds: 1)),
    );
    notifyListeners();
  }

  int get draftHoldRemainingSeconds {
    final DateTime? exp = _draft.holdExpiresAt;
    if (exp == null) return 0;
    final int sec = exp.difference(DateTime.now()).inSeconds;
    return sec < 0 ? 0 : sec;
  }

  String? applyCoupon(String rawCode) {
    final String code = rawCode.trim().toUpperCase();
    if (code.isEmpty) return 'أدخل كود الكوبون أولاً.';
    final Coupon? c = findCoupon(code);
    if (c == null || !c.isActive) {
      return 'الكوبون غير صالح أو منتهي (جرّب BARBER20).';
    }
    if (draftSubtotal < c.minOrder) {
      return 'الحد الأدنى لهذا الكوبون هو ${c.minOrder} ج.م.';
    }
    _draft = _draft.copyWith(couponCode: c.code);
    notifyListeners();
    return null;
  }

  void removeCoupon() {
    _draft = _draft.copyWith(clearCoupon: true);
    notifyListeners();
  }

  Booking createBookingFromDraft() {
    final String salonId = _draft.salonId ?? searchableSalons.first.id;
    final List<Barber> salonBarbers = barbersForSalon(salonId);
    final String resolvedBarberId = _draft.barberId ??
        salonBarbers
            .firstWhere(
              (Barber b) => b.isAvailable,
              orElse: () => salonBarbers.first,
            )
            .id;
    final DateTime start = _draft.selectedStartTime ??
        DateTime.now().add(const Duration(hours: 2));
    final int dur = draftDurationMin;
    final int sub = draftSubtotal;
    final int disc = draftDiscount;
    final int total = (sub - disc).clamp(0, 100000);
    final String code = 'BG-${2100 + _bookings.length}';
    final SavedAddress? addr = _addresses.cast<SavedAddress?>().firstWhere(
          (SavedAddress? a) => a?.id == _draft.selectedAddressId,
          orElse: () => defaultAddress,
        );

    final Booking created = Booking(
      id: _nextId('bk'),
      code: code,
      customerId: _customer.id,
      customerName: _customer.name,
      customerPhone: _customer.phone,
      salonId: salonId,
      barberId: resolvedBarberId,
      serviceIds: _draft.serviceIds.isEmpty
          ? <String>[servicesForSalon(salonId).first.id]
          : List<String>.from(_draft.serviceIds),
      serviceType: _draft.serviceType,
      homeAddress:
          _draft.serviceType == ServiceType.homeService ? addr?.formattedAddress : null,
      startTime: start,
      endTime: start.add(Duration(minutes: dur)),
      subtotalPrice: sub,
      discountAmount: disc,
      totalPrice: total,
      totalDurationMin: dur,
      status: BookingStatus.pending,
      paymentMethod: _draft.paymentMethod,
      couponCode: _draft.couponCode,
      catalogStyleId: _draft.catalogStyleId,
      referenceImageLabel: _draft.referenceImageLabel,
      referenceCompressedKb: _draft.referenceCompressedKb,
      notes: _draft.notes.trim().isEmpty ? null : _draft.notes.trim(),
      queuePosition: _bookings
              .where(
                (Booking b) =>
                    b.barberId == resolvedBarberId && b.status.isActiveQueue,
              )
              .length +
          1,
      isFastestSlot: _draft.isFastestSlot,
      createdAt: DateTime.now(),
    );

    _bookings = <Booking>[created, ..._bookings];
    _lastCreatedBookingId = created.id;

    // خصم من المحفظة عند الدفع بالمحفظة
    if (_draft.paymentMethod == PaymentMethod.wallet ||
        _draft.paymentMethod == PaymentMethod.deposit) {
      final int paid = _draft.paymentMethod == PaymentMethod.deposit
          ? (total * AppConfig.mockDepositRatio).round()
          : total;
      if (_customer.walletBalance >= paid) {
        _customer = _customer.copyWith(
          walletBalance: _customer.walletBalance - paid,
        );
        _walletTransactions = <WalletTransaction>[
          WalletTransaction(
            id: _nextId('wt'),
            title: _draft.paymentMethod == PaymentMethod.deposit
                ? 'عربون حجز #$code'
                : 'دفع حجز #$code',
            subtitle: salonById(salonId)?.name ?? 'BarberGo',
            amount: paid,
            isCredit: false,
            date: DateTime.now(),
          ),
          ..._walletTransactions,
        ];
      }
    }

    _pushNotification(
      title: 'تم إرسال طلب الحجز #$code',
      body:
          'بانتظار تأكيد ${salonById(salonId)?.name ?? 'الصالون'} مع ${barberById(resolvedBarberId)?.name ?? 'الحلاق'}.',
      icon: Icons.schedule_rounded,
      color: AppColors.gold,
      bookingId: created.id,
    );

    _draft = BookingDraft(
      salonId: salonId,
      selectedAddressId: defaultAddress.id,
    );
    notifyListeners();
    return created;
  }

  // -------------------- تحديثات الحجز والطابور الحي --------------------
  void updateBookingStatus(
    String bookingId,
    BookingStatus newStatus, {
    String? reason,
  }) {
    Booking? updated;
    _bookings = _bookings.map((Booking b) {
      if (b.id != bookingId) return b;
      updated = b.copyWith(
        status: newStatus,
        cancelReason: reason ?? b.cancelReason,
      );
      return updated!;
    }).toList();

    if (updated == null) return;
    if (newStatus == BookingStatus.noShow &&
        updated!.customerId == _customer.id) {
      _customer = _customer.copyWith(noShowCount: _customer.noShowCount + 1);
    }
    if (newStatus == BookingStatus.completed &&
        updated!.customerId == _customer.id) {
      _customer = _customer.copyWith(
        loyaltyPoints: _customer.loyaltyPoints + 40,
      );
    }
    _recomputeQueuePositions(updated!.barberId);
    _pushNotification(
      title: 'تحديث الحجز #${updated!.code}',
      body: 'أصبحت حالة حجزك الآن: ${newStatus.labelAr}.',
      icon: newStatus.icon,
      color: newStatus.color,
      bookingId: updated!.id,
    );
    notifyListeners();
  }

  void _recomputeQueuePositions(String barberId) {
    final List<Booking> active = _bookings
        .where(
          (Booking b) => b.barberId == barberId && b.status.isActiveQueue,
        )
        .toList()
      ..sort((Booking a, Booking b) => a.startTime.compareTo(b.startTime));
    final Map<String, int> posMap = <String, int>{};
    for (int i = 0; i < active.length; i++) {
      posMap[active[i].id] = i + 1;
    }
    _bookings = _bookings
        .map(
          (Booking b) => posMap.containsKey(b.id)
              ? b.copyWith(queuePosition: posMap[b.id])
              : b,
        )
        .toList();
  }

  void rescheduleBooking(String bookingId, DateTime newStartTime) {
    _bookings = _bookings.map((Booking b) {
      if (b.id != bookingId) return b;
      return b.copyWith(
        startTime: newStartTime,
        endTime: newStartTime.add(Duration(minutes: b.totalDurationMin)),
        status: BookingStatus.confirmed,
        estimatedDelayMin: 0,
      );
    }).toList();
    _pushNotification(
      title: 'تمت إعادة جدولة الحجز',
      body: 'تم تحديث موعد حجزك وتثبيته بنجاح.',
      icon: Icons.event_repeat_rounded,
      color: AppColors.info,
      bookingId: bookingId,
    );
    notifyListeners();
  }

  /// زر "تأخير +15 دقيقة" المتسلسل من وثيقة التحليل.
  int shiftQueueDelay(String barberId, {int minutes = AppConfig.queueDelayStepMinutes}) {
    int affected = 0;
    final DateTime now = DateTime.now();
    _bookings = _bookings.map((Booking b) {
      final bool isSameDay = b.startTime.year == now.year &&
          b.startTime.month == now.month &&
          b.startTime.day == now.day;
      if (b.barberId == barberId &&
          isSameDay &&
          (b.status == BookingStatus.confirmed ||
              b.status == BookingStatus.checkedIn ||
              b.status == BookingStatus.pending)) {
        affected++;
        return b.copyWith(estimatedDelayMin: b.estimatedDelayMin + minutes);
      }
      return b;
    }).toList();

    _pushNotification(
      title: 'تنبيه تأخير +$minutes دقيقة',
      body:
          'أعلن ${barberById(barberId)?.name ?? 'الحلاق'} عن تأخير $minutes دقيقة؛ تم تحديث وقتك المتوقع تلقائياً.',
      icon: Icons.update_rounded,
      color: AppColors.warning,
    );
    notifyListeners();
    return affected;
  }

  // -------------------- التقييمات الموثقة المزدوجة --------------------
  String? submitReview({
    required String bookingId,
    required int salonRating,
    required int barberRating,
    required String comment,
    List<String> tags = const <String>[],
  }) {
    final Booking? b = bookingById(bookingId);
    if (b == null) return 'الحجز غير موجود.';
    if (b.status != BookingStatus.completed) {
      return 'يمكن تقييم الحجوزات المكتملة فقط.';
    }
    if (b.isReviewed || _reviews.any((Review r) => r.bookingId == bookingId)) {
      return 'تم تقييم هذا الحجز مسبقاً.';
    }
    final Review rev = Review(
      id: _nextId('rev'),
      bookingId: bookingId,
      customerName: _customer.name,
      salonId: b.salonId,
      barberId: b.barberId,
      salonRating: salonRating,
      barberRating: barberRating,
      comment: comment.trim().isEmpty ? 'تجربة ممتازة!' : comment.trim(),
      createdAt: DateTime.now(),
      tags: tags,
    );
    _reviews = <Review>[rev, ..._reviews];
    _bookings = _bookings
        .map((Booking item) =>
            item.id == bookingId ? item.copyWith(isReviewed: true) : item)
        .toList();
    // تحديث المتوسط
    final List<Review> sRevs = reviewsForSalon(b.salonId);
    final double sAvg = sRevs.fold<int>(0, (int a, Review r) => a + r.salonRating) /
        sRevs.length;
    _salons = _salons
        .map((Salon s) => s.id == b.salonId
            ? s.copyWith(avgRating: sAvg, reviewsCount: s.reviewsCount + 1)
            : s)
        .toList();
    final List<Review> bRevs = reviewsForBarber(b.barberId);
    final double bAvg =
        bRevs.fold<int>(0, (int a, Review r) => a + r.barberRating) / bRevs.length;
    _barbers = _barbers
        .map((Barber br) => br.id == b.barberId
            ? br.copyWith(avgRating: bAvg, reviewsCount: br.reviewsCount + 1)
            : br)
        .toList();
    notifyListeners();
    return null;
  }

  void replyToReview(String reviewId, String reply) {
    _reviews = _reviews
        .map((Review r) => r.id == reviewId ? r.copyWith(ownerReply: reply) : r)
        .toList();
    notifyListeners();
  }

  // -------------------- المحفظة والولاء والإشعارات وقائمة الانتظار --------------------
  void topUpWallet(int amount) {
    _customer = _customer.copyWith(walletBalance: _customer.walletBalance + amount);
    _walletTransactions = <WalletTransaction>[
      WalletTransaction(
        id: _nextId('wt'),
        title: 'شحن المحفظة (محاكاة)',
        subtitle: 'بطاقة بنكية محفوظة',
        amount: amount,
        isCredit: true,
        date: DateTime.now(),
      ),
      ..._walletTransactions,
    ];
    notifyListeners();
  }

  void addPaymentCard(SavedPaymentCard card) {
    _paymentCards = <SavedPaymentCard>[card, ..._paymentCards];
    notifyListeners();
  }

  String? redeemLoyaltyPoints(int pointsCost, String couponCode, int discountValue) {
    if (_customer.loyaltyPoints < pointsCost) {
      return 'رصيد النقاط غير كافٍ.';
    }
    _customer = _customer.copyWith(
      loyaltyPoints: _customer.loyaltyPoints - pointsCost,
    );
    _coupons = <Coupon>[
      Coupon(
        id: _nextId('cp'),
        code: couponCode,
        title: 'مكافأة ولاء $discountValue ج.م',
        description: 'تم استبدالها بـ $pointsCost نقطة ولاء.',
        isPercent: false,
        value: discountValue,
        minOrder: 0,
        expiryLabel: 'صالح لمدة 30 يوماً',
      ),
      ..._coupons,
    ];
    notifyListeners();
    return null;
  }

  void markAllNotificationsRead() {
    _notifications =
        _notifications.map((AppNotification n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  void markNotificationRead(String id) {
    _notifications = _notifications
        .map((AppNotification n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
  }

  void _pushNotification({
    required String title,
    required String body,
    required IconData icon,
    required Color color,
    String? bookingId,
  }) {
    _notifications = <AppNotification>[
      AppNotification(
        id: _nextId('n'),
        title: title,
        body: body,
        createdAt: DateTime.now(),
        icon: icon,
        accentColor: color,
        bookingId: bookingId,
      ),
      ..._notifications,
    ];
  }

  void joinWaitlist({
    required String salonId,
    required String barberId,
    required String preferredWindow,
  }) {
    _waitlist = <WaitlistEntry>[
      WaitlistEntry(
        id: _nextId('wl'),
        salonId: salonId,
        barberId: barberId,
        preferredWindow: preferredWindow,
        createdAt: DateTime.now(),
      ),
      ..._waitlist,
    ];
    notifyListeners();
  }

  void leaveWaitlist(String entryId) {
    _waitlist = _waitlist.where((WaitlistEntry e) => e.id != entryId).toList();
    notifyListeners();
  }

  void simulateWaitlistAlert(WaitlistEntry entry) {
    final Barber? barber = barberById(entry.barberId);
    _pushNotification(
      title: 'تم إلغاء موعد — فرصتك الآن!',
      body:
          'أصبح موعد اليوم 7:00 م متاحاً لدى ${barber?.name ?? 'حلاقك المفضل'} (${entry.preferredWindow}).',
      icon: Icons.bolt_rounded,
      color: AppColors.success,
    );
    notifyListeners();
  }

  // -------------------- المحادثة الفورية (رد آلي بعد ثانية) --------------------
  void sendChatMessage({
    required UserRole senderRole,
    required String text,
  }) {
    final String clean = text.trim();
    if (clean.isEmpty) return;
    final bool fromCustomer = senderRole == UserRole.customer;
    _chatMessages = <ChatMessage>[
      ..._chatMessages,
      ChatMessage(
        id: _nextId('m'),
        senderRole: senderRole,
        senderName: fromCustomer ? _customer.name : activeBarber.name,
        text: clean,
        sentAt: DateTime.now(),
      ),
    ];
    notifyListeners();

    final Timer timer = Timer(const Duration(seconds: 1), () {
      final String reply = fromCustomer
          ? 'تم استلام رسالتك يا أستاذ أحمد، تحت أمرك وفي انتظارك في الموعد!'
          : 'شكراً لتواصلك يا كابتن كريم، سأكون موجوداً في الوقت المحدد إن شاء الله.';
      _chatMessages = <ChatMessage>[
        ..._chatMessages,
        ChatMessage(
          id: _nextId('m'),
          senderRole: fromCustomer ? UserRole.barber : UserRole.customer,
          senderName: fromCustomer ? activeBarber.name : _customer.name,
          text: reply,
          sentAt: DateTime.now(),
        ),
      ];
      notifyListeners();
    });
    _timers.add(timer);
  }

  // -------------------- لوحة الحلاق --------------------
  void toggleBarberAvailability(String barberId) {
    _barbers = _barbers
        .map((Barber b) =>
            b.id == barberId ? b.copyWith(isAvailable: !b.isAvailable) : b)
        .toList();
    notifyListeners();
  }

  void updateBarberSchedule(String barberId, List<BarberDaySchedule> schedule) {
    _barbers = _barbers
        .map((Barber b) => b.id == barberId ? b.copyWith(schedule: schedule) : b)
        .toList();
    notifyListeners();
  }

  void addBarberVacation(String barberId, String label) {
    _barbers = _barbers
        .map((Barber b) => b.id == barberId
            ? b.copyWith(vacationDates: <String>[...b.vacationDates, label])
            : b)
        .toList();
    notifyListeners();
  }

  void addPortfolioItem(String barberId, PortfolioItem item) {
    _barbers = _barbers
        .map((Barber b) => b.id == barberId
            ? b.copyWith(portfolio: <PortfolioItem>[item, ...b.portfolio])
            : b)
        .toList();
    notifyListeners();
  }

  void deletePortfolioItem(String barberId, String itemId) {
    _barbers = _barbers
        .map((Barber b) => b.id == barberId
            ? b.copyWith(
                portfolio:
                    b.portfolio.where((PortfolioItem p) => p.id != itemId).toList(),
              )
            : b)
        .toList();
    notifyListeners();
  }

  void requestWithdrawal(int amount, String method) {
    _withdrawals = <WithdrawalRecord>[
      WithdrawalRecord(
        id: _nextId('wd'),
        amount: amount,
        method: method,
        statusLabel: 'قيد المراجعة',
        date: DateTime.now(),
      ),
      ..._withdrawals,
    ];
    notifyListeners();
  }

  void uploadVerificationDoc(String docId, String fileName) {
    _verificationDocs = _verificationDocs
        .map((VerificationDoc d) => d.id == docId
            ? d.copyWith(
                status: VerificationDocStatus.pending,
                fileName: fileName,
              )
            : d)
        .toList();
    notifyListeners();
  }

  // -------------------- إدارة الخدمات / العروض / الكوبونات / الفروع / الفريق --------------------
  void saveService(BarberService service, {bool isNew = false}) {
    if (isNew) {
      _services = <BarberService>[
        BarberService(
          id: _nextId('srv'),
          salonId: service.salonId,
          name: service.name,
          description: service.description,
          category: service.category,
          price: service.price,
          durationMinutes: service.durationMinutes,
          isActive: service.isActive,
          icon: service.icon,
        ),
        ..._services,
      ];
    } else {
      _services = _services
          .map((BarberService s) => s.id == service.id ? service : s)
          .toList();
    }
    notifyListeners();
  }

  void deleteService(String serviceId) {
    _services = _services.where((BarberService s) => s.id != serviceId).toList();
    notifyListeners();
  }

  void saveOffer(PromoOffer offer, {bool isNew = false}) {
    if (isNew) {
      _offers = <PromoOffer>[
        PromoOffer(
          id: _nextId('of'),
          salonId: offer.salonId,
          title: offer.title,
          subtitle: offer.subtitle,
          badge: offer.badge,
          couponCode: offer.couponCode,
          paletteIndex: offer.paletteIndex,
          validUntilLabel: offer.validUntilLabel,
          isActive: offer.isActive,
        ),
        ..._offers,
      ];
    } else {
      _offers =
          _offers.map((PromoOffer o) => o.id == offer.id ? offer : o).toList();
    }
    notifyListeners();
  }

  void deleteOffer(String offerId) {
    _offers = _offers.where((PromoOffer o) => o.id != offerId).toList();
    notifyListeners();
  }

  void saveCoupon(Coupon coupon, {bool isNew = false}) {
    if (isNew) {
      _coupons = <Coupon>[
        Coupon(
          id: _nextId('cp'),
          code: coupon.code.toUpperCase(),
          title: coupon.title,
          description: coupon.description,
          isPercent: coupon.isPercent,
          value: coupon.value,
          minOrder: coupon.minOrder,
          expiryLabel: coupon.expiryLabel,
          isActive: coupon.isActive,
        ),
        ..._coupons,
      ];
    } else {
      _coupons =
          _coupons.map((Coupon c) => c.id == coupon.id ? coupon : c).toList();
    }
    notifyListeners();
  }

  void deleteCoupon(String couponId) {
    _coupons = _coupons.where((Coupon c) => c.id != couponId).toList();
    notifyListeners();
  }

  void saveBranch(SalonBranch branch, {bool isNew = false}) {
    if (isNew) {
      _branches = <SalonBranch>[
        SalonBranch(
          id: _nextId('br'),
          salonId: branch.salonId,
          name: branch.name,
          district: branch.district,
          address: branch.address,
          phone: branch.phone,
          workingHours: branch.workingHours,
          isOpenNow: branch.isOpenNow,
          chairsCount: branch.chairsCount,
        ),
        ..._branches,
      ];
    } else {
      _branches = _branches
          .map((SalonBranch b) => b.id == branch.id ? branch : b)
          .toList();
    }
    notifyListeners();
  }

  void inviteBarber({
    required String salonId,
    required String name,
    required String specialty,
    required int commissionPercent,
  }) {
    _barbers = <Barber>[
      ..._barbers,
      Barber(
        id: _nextId('b'),
        salonId: salonId,
        name: name.trim(),
        specialty: specialty.trim().isEmpty ? 'حلاق عام' : specialty.trim(),
        bio: 'عضو جديد تمت إضافته عبر دعوة صاحب الصالون.',
        yearsExperience: 3,
        avgRating: 4.5,
        reviewsCount: 0,
        isAvailable: true,
        isActive: true,
        commissionPercent: commissionPercent,
        paletteIndex: _barbers.length + 1,
        nextAvailableLabel: 'اليوم 6:00 م',
        portfolio: const <PortfolioItem>[],
        schedule: activeBarber.schedule,
        isVerified: false,
      ),
    ];
    notifyListeners();
  }

  void updateBarberCommission(String barberId, int percent) {
    _barbers = _barbers
        .map((Barber b) =>
            b.id == barberId ? b.copyWith(commissionPercent: percent) : b)
        .toList();
    notifyListeners();
  }

  void toggleBarberActive(String barberId) {
    _barbers = _barbers
        .map((Barber b) =>
            b.id == barberId ? b.copyWith(isActive: !b.isActive) : b)
        .toList();
    notifyListeners();
  }

  // -------------------- الشكاوى وإدارة المنصة (Super Admin) --------------------
  void submitComplaint({
    required String subject,
    required String message,
    required String salonName,
  }) {
    _complaints = <ComplaintTicket>[
      ComplaintTicket(
        id: _nextId('cmp'),
        subject: subject.trim(),
        message: message.trim(),
        customerName: _customer.name,
        salonName: salonName,
        status: ComplaintStatus.open,
        createdAt: DateTime.now(),
      ),
      ..._complaints,
    ];
    notifyListeners();
  }

  void updateComplaintStatus(
    String id,
    ComplaintStatus status, {
    String? resolutionNote,
  }) {
    _complaints = _complaints
        .map((ComplaintTicket c) => c.id == id
            ? c.copyWith(status: status, resolutionNote: resolutionNote)
            : c)
        .toList();
    notifyListeners();
  }

  void setSalonApproval(String salonId, ApprovalStatus status) {
    _salons = _salons.map((Salon s) {
      if (s.id != salonId) return s;
      return s.copyWith(
        approvalStatus: status,
        subscriptionStatus: status == ApprovalStatus.approved
            ? SubscriptionStatus.active
            : s.subscriptionStatus,
        isOpenNow: status == ApprovalStatus.approved ? true : s.isOpenNow,
        availableToday:
            status == ApprovalStatus.approved ? true : s.availableToday,
      );
    }).toList();
    notifyListeners();
  }

  void setSalonSubscription(String salonId, SubscriptionStatus status) {
    _salons = _salons.map((Salon s) {
      if (s.id != salonId) return s;
      return s.copyWith(
        subscriptionStatus: status,
        subscriptionEndsAt: status == SubscriptionStatus.active
            ? DateTime.now().add(const Duration(days: 30))
            : DateTime.now().subtract(const Duration(days: 1)),
      );
    }).toList();
    notifyListeners();
  }

  void saveCatalogStyle(CatalogStyle style, {bool isNew = false}) {
    if (isNew) {
      _catalogStyles = <CatalogStyle>[
        CatalogStyle(
          id: _nextId('st'),
          title: style.title,
          category: style.category,
          description: style.description,
          tags: style.tags,
          recommendedDurationMin: style.recommendedDurationMin,
          suitableFaces: style.suitableFaces,
          suitableHairTypes: style.suitableHairTypes,
          paletteIndex: _catalogStyles.length,
          icon: style.icon,
        ),
        ..._catalogStyles,
      ];
    } else {
      _catalogStyles = _catalogStyles
          .map((CatalogStyle s) => s.id == style.id ? style : s)
          .toList();
    }
    notifyListeners();
  }

  void deleteCatalogStyle(String styleId) {
    _catalogStyles =
        _catalogStyles.where((CatalogStyle s) => s.id != styleId).toList();
    notifyListeners();
  }
}
