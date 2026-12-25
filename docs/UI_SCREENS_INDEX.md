# فهرس الشاشات الاسترشادية لتطبيق BarberGo (Reference UI Index)

يضم هذا الملف الجرد الكامل لجميع الشاشات الاسترشادية الموجودة داخل مجلد `mobile/` (والمستخرجة من [barbergo_system_analysis.md](./barbergo_system_analysis.md)) كمرجع عملي للطلاب، حيث يبني **كل طالب نسخته المستقلة والكاملة** من فكرة المشروع من وجهة نظره وهويته البصرية وقراراته المعمارية.

## ملخص سريع
- **إجمالي شاشات التطبيق:** `83` شاشة (منها `4` شاشات غلاف للتنقل السفلي `Shell` و`79` شاشة وظيفية وحالات نظام)، بالإضافة إلى أداة المعاينة المؤقتة `UiExplorerScreen` داخل `mobile/lib/dev_preview/`.
- **أداة المعاينة (مؤقتة):** مفعّلة عبر الثابت `kEnableUiExplorer = true` في `mobile/lib/core/config/app_config.dart` ويمكن فصلها لاحقاً بحذف `dev_preview/` وتعطيل الثابت.
- **مفاتيح المحاكاة السريعة:**
  - رمز التحقق `OTP` الصحيح: **`1234`** (أي رمز آخر يُظهر رسالة خطأ).
  - كوبون الخصم: **`BARBER20`** (خصم 20%).
  - كوبون إضافي: **`CAIRO50`** (خصم 50 ج.م على الطلبات من 200 ج.م فأكثر).
  - مدة قفل الموعد (`HOLD`): **5 دقائق** مع زر لمحاكاة انتهاء المهلة أو تعارض الموعد.
  - زر **تأخير +15 دقيقة** في لوحة الحلاق يرحّل الأوقات المتوقعة لباقي حجوزات اليوم ويرسل إشعاراً فورياً للعميل.
  - قاعدة **عدم الحضور (`No-Show`):** تكرارها `3` مرات يقيّد الحجز الفوري (مع شاشة حالة واضحة وإمكانية اختبارها).
  - قاعدة **انتهاء اشتراك الصالون:** صالون `صالون النخبة — الزمالك` مهيأ باشتراك منتهٍ ليختفي من نتائج البحث الجديدة تلقائياً مع بقاء الحجز المؤكد المسبق قابلاً للإتمام، ويمكن تبديل حالة أي اشتراك من لوحة `مدير المنصة`.

---

## حالات الحجز المدعومة (Booking State Machine)
تغطي النسخة جميع حالات وثيقة التحليل (8 حالات) بالإضافة إلى حالة `في الطريق` لخدمة الحلاقة المنزلية:
1. `hold` — قفل مؤقت (5 دقائق أثناء إتمام الحجز)
2. `pending` — قيد الانتظار (بانتظار موافقة الصالون/الحلاق)
3. `confirmed` — مؤكد
4. `onTheWay` — في الطريق *(الحلاقة المنزلية — المرحلة الثانية)*
5. `checkedIn` — تم الوصول / في الطابور (`Live Queue`)
6. `inProgress` — قيد التنفيذ
7. `completed` — مكتمل *(يفتح التقييم الموثق المزدوج لمدة 7 أيام)*
8. `cancelled` — ملغى *(يحرر الفترة الزمنية فوراً)*
9. `noShow` — لم يحضر *(بعد 15 دقيقة من الموعد، ويزيد عداد عدم الحضور)*

---

## الجدول الشامل للشاشات (83 شاشة)

### 1. التهيئة والمصادقة (`onboarding_auth`) — 10 شاشات
| # | اسم الشاشة | الدور | مسار التنقل (`Route`) | مسار الملف (`mobile/...`) | المحاكاة المنفذة | الأولوية | النطاق |
| :-: | :--- | :--- | :--- | :--- | :--- | :-: | :--- |
| 1 | شاشة البداية (`Splash`) | مشترك | `/` | `lib/features/onboarding_auth/splash_screen.dart` | عرض الشعار والانتقال التلقائي بعد لحظة للجولة أو الشاشة الرئيسية | P0 | أساسي (MVP) |
| 2 | الجولة التعريفية (`Onboarding`) | مشترك | `/onboarding` | `lib/features/onboarding_auth/onboarding_screen.dart` | 3 شرائح (البحث الجغرافي، Style Brief، التتبع اللحظي) مع تخطي وتنقل | P0 | أساسي (MVP) |
| 3 | اختيار نوع الحساب/الدور | مشترك | `/auth/role` | `lib/features/onboarding_auth/role_selection_screen.dart` | تحديد الدور (عميل/حلاق/صاحب صالون/مدير منصة للمعاينة) وحفظه في المتجر | P0 | أساسي (MVP) |
| 4 | تسجيل الدخول | مشترك | `/auth/login` | `lib/features/onboarding_auth/login_screen.dart` | تحقق من المدخلات، تبديل الدور السريع، والانتقال للـ OTP أو اللوحة | P0 | أساسي (MVP) |
| 5 | إنشاء حساب جديد | مشترك | `/auth/register` | `lib/features/onboarding_auth/register_screen.dart` | حقول ديناميكية حسب الدور (عميل/حلاق/صاحب صالون) وإرسال للتحقق | P0 | أساسي (MVP) |
| 6 | التحقق برمز `OTP` | مشترك | `/auth/otp` | `lib/features/onboarding_auth/otp_verification_screen.dart` | قبول `1234` فقط، رسالة خطأ لأي رمز آخر، ومؤقت عد تنازلي لإعادة الإرسال | P0 | أساسي (MVP) |
| 7 | نسيت كلمة المرور | مشترك | `/auth/forgot-password` | `lib/features/onboarding_auth/forgot_password_screen.dart` | إدخال رقم الهاتف وإرسال رمز محاكى إلى شاشة `OTP` | P1 | أساسي (MVP) |
| 8 | إعادة تعيين كلمة المرور | مشترك | `/auth/reset-password` | `lib/features/onboarding_auth/reset_password_screen.dart` | مطابقة كلمتي المرور ومؤشر قوة ثم تأكيد العودة لتسجيل الدخول | P1 | أساسي (MVP) |
| 9 | استكمال الملف الشخصي | مشترك | `/auth/complete-profile` | `lib/features/onboarding_auth/complete_profile_screen.dart` | حفظ الاسم والحي والاهتمامات/التخصص داخل `MockAppStore` | P1 | أساسي (MVP) |
| 10 | طلب صلاحية الموقع | مشترك | `/auth/location-permission` | `lib/features/onboarding_auth/location_permission_screen.dart` | محاكاة منح الصلاحية وتحديد أقرب حي في القاهرة أو الاختيار اليدوي | P0 | أساسي (MVP) |

### 2. استكشاف العميل والصالونات (`customer_home`) — 10 شاشات
| # | اسم الشاشة | الدور | مسار التنقل (`Route`) | مسار الملف (`mobile/...`) | المحاكاة المنفذة | الأولوية | النطاق |
| :-: | :--- | :--- | :--- | :--- | :--- | :-: | :--- |
| 11 | غلاف تنقل العميل (`Shell`) | عميل | `/customer` | `lib/features/customer_home/customer_shell_screen.dart` | شريط تنقل سفلي بين الرئيسية، الكتالوج، حجوزاتي، وحسابي | P0 | أساسي (MVP) |
| 12 | الرئيسية للعميل | عميل | `/customer/home` | `lib/features/customer_home/customer_home_screen.dart` | منتقي العنوان، شريط الحجز النشط، زر `احجز نفس قصتي الأخيرة`، بانرات، فئات، أقرب وأعلى الصالونات | P0 | أساسي (MVP) |
| 13 | البحث المتقدم والفلاتر | عميل | `/customer/search` | `lib/features/customer_home/search_salons_screen.dart` | بحث فوري ونافذة فلاتر (السعر، التقييم، المسافة، متاح اليوم، منزلي/صالون، التصنيف) مع إخفاء المنتهية اشتراكاتهم | P0 | أساسي (MVP) |
| 14 | عرض الخريطة التفاعلية | عميل | `/customer/map` | `lib/features/customer_home/salons_map_screen.dart` | خريطة القاهرة مرسومة بـ Flutter مع دبابيس قابلة للنقر وبطاقة معاينة وتبديل للقائمة | P0 | أساسي (MVP) |
| 15 | المفضلة | عميل | `/customer/favorites` | `lib/features/customer_home/favorites_screen.dart` | عرض الصالونات المفضلة وإزالة/إضافة فورية مع حالة فارغة | P1 | أساسي (MVP) |
| 16 | الإشعارات | عميل | `/customer/notifications` | `lib/features/customer_home/notifications_screen.dart` | قائمة الإشعارات (تأكيد، تذكير، اقتراب الدور، تأخير +15د، انتظار ذكي) وتعيين الكل كمقروء | P0 | أساسي (MVP) |
| 17 | تفاصيل الصالون | عميل | `/customer/salon-details` | `lib/features/salon_profile/salon_details_screen.dart` | معرض صور محاكى، معلومات ومواعيد، خريطة مصغرة، تبويبات (الخدمات/الحلاقين/التقييمات)، مفضلة، حجز ومحادثة | P0 | أساسي (MVP) |
| 18 | ملف الحلاق ومعرض أعماله | عميل | `/customer/barber-profile` | `lib/features/salon_profile/barber_profile_screen.dart` | التخصص والخبرة والتقييم، جدول مستقل، معرض أعمال بمعاينة مكبرة، تقييمات، حجز مباشر أو قائمة انتظار | P0 | أساسي (MVP) |
| 19 | قائمة الانتظار الذكية *(م2)* | عميل | `/customer/waitlist` | `lib/features/customer_home/smart_waitlist_screen.dart` | الانضمام/الانسحاب من قائمة الانتظار لحلاق مشغول + زر محاكاة إشعار إلغاء موعد | P2 | أساسي (MVP) |
| 20 | تفاصيل العرض | عميل | `/customer/offer-details` | `lib/features/customer_home/offer_details_screen.dart` | عرض تفاصيل البانر ونسخ الكوبون المرتبط والانتقال السريع للصالون | P2 | أساسي (MVP) |

### 3. كتالوج القصات العام (`style_catalog`) — 4 شاشات
| # | اسم الشاشة | الدور | مسار التنقل (`Route`) | مسار الملف (`mobile/...`) | المحاكاة المنفذة | الأولوية | النطاق |
| :-: | :--- | :--- | :--- | :--- | :--- | :-: | :--- |
| 21 | كتالوج القصات | عميل | `/catalog` | `lib/features/style_catalog/style_catalog_screen.dart` | تصفية بالتصنيف والبحث، إظهار الوسوم والمدة المقترحة، ومدخل لمستشار القصات الذكي | P0 | أساسي (MVP) |
| 22 | تفاصيل القصة | عميل | `/catalog/details` | `lib/features/style_catalog/style_details_screen.dart` | معاينة بصرية، المدة المقترحة، ملاءمة شكل الوجه/الشعر، وزر `احجز بهذه القصة` | P1 | أساسي (MVP) |
| 23 | مستشار القصات الذكي *(م2)* | عميل | `/catalog/ai-advisor` | `lib/features/style_catalog/ai_style_advisor_screen.dart` | استبيان تفاعلي (شكل الوجه، نوع الشعر، اللحية) يقترح قصات مطابقة من الكتالوج | P2 | أساسي (MVP) |
| 24 | أرشيف القصات المرجعية | عميل | `/catalog/archive` | `lib/features/style_catalog/style_archive_screen.dart` | أرشيف صور وملاحظات الحجوزات السابقة مع زر `احجز نفس القصة` (`Rebook Last Cut`) | P1 | أساسي (MVP) |

### 4. رحلة الحجز للعميل — إنشاء الحجز (`customer_booking`) — 8 شاشات
| # | اسم الشاشة | الدور | مسار التنقل (`Route`) | مسار الملف (`mobile/...`) | المحاكاة المنفذة | الأولوية | النطاق |
| :-: | :--- | :--- | :--- | :--- | :--- | :-: | :--- |
| 25 | اختيار الخدمات | عميل | `/booking/services` | `lib/features/customer_booking/select_services_screen.dart` | اختيار متعدد مع حساب السعر الإجمالي والمدة بالدقائق تلقائياً | P0 | أساسي (MVP) |
| 26 | اختيار الحلاق | عميل | `/booking/barber` | `lib/features/customer_booking/select_barber_screen.dart` | اختيار حلاق محدد أو خيار `أقرب حلاق متاح (Fastest Slot)` | P0 | أساسي (MVP) |
| 27 | نوع الخدمة (صالون/منزل) | عميل | `/booking/service-type` | `lib/features/customer_booking/select_service_type_screen.dart` | التبديل بين الصالون والمنزل *(م2)* مع اختيار عنوان وإضافة رسوم الزيارة | P1 | أساسي (MVP) |
| 28 | اختيار التاريخ والموعد | عميل | `/booking/datetime` | `lib/features/customer_booking/select_datetime_screen.dart` | محرك مواعيد ديناميكي يطبّق قاعدة `Duration Fit` (متاح/محجوز/ذروة/استراحة/غير كافٍ للمدة) ويبدأ قفل `HOLD` 5 دقائق | P0 | أساسي (MVP) |
| 29 | تخصيص القصة (`Style Brief`) | عميل | `/booking/style-brief` | `lib/features/customer_booking/style_brief_screen.dart` | اختيار من الكتالوج أو الأرشيف أو محاكاة رفع صورة مرجعية مع ضغط (`1.8 MB → 310 KB`) وملاحظات للحلاق | P0 | أساسي (MVP) |
| 30 | ملخص الحجز والكوبون | عميل | `/booking/summary` | `lib/features/customer_booking/booking_summary_screen.dart` | عداد قفل `HOLD` الحي + محاكاة انتهاء المهلة، تطبيق كوبون `BARBER20` (20%)، وفحص قيد `No-Show` | P0 | أساسي (MVP) |
| 31 | اختيار وسيلة الدفع | عميل | `/booking/payment` | `lib/features/customer_booking/payment_method_screen.dart` | نقدي/بطاقة/محفظة/عربون محاكاة مع نافذة معالجة `1.5` ثانية وإنشاء الحجز فعلياً في المتجر | P0 | أساسي (MVP) |
| 32 | تأكيد الحجز والتذكرة (`QR`) | عميل | `/booking/confirmation` | `lib/features/customer_booking/booking_confirmation_screen.dart` | تذكرة رقمية برمز `QR` مرسوم محلياً وكود الحجز وروابط لمتتبع الطابور وحجوزاتي | P0 | أساسي (MVP) |

### 5. رحلة الحجز للعميل — المتابعة والتتبع (`live_queue`) — 7 شاشات
| # | اسم الشاشة | الدور | مسار التنقل (`Route`) | مسار الملف (`mobile/...`) | المحاكاة المنفذة | الأولوية | النطاق |
| :-: | :--- | :--- | :--- | :--- | :--- | :-: | :--- |
| 33 | حجوزاتي | عميل | `/customer/bookings` | `lib/features/live_queue/my_bookings_screen.dart` | تبويبات القادمة/المكتملة/الملغاة، زر `Rebook Last Cut`، وبطاقات محدثة لحظياً من المتجر | P0 | أساسي (MVP) |
| 34 | تفاصيل الحجز والـ `Stepper` | عميل | `/booking/details` | `lib/features/live_queue/booking_details_screen.dart` | شريط تقدم حي لجميع الحالات، معاينة `QR` و`Style Brief`، تسجيل الوصول، إعادة جدولة، إلغاء، وتقييم | P0 | أساسي (MVP) |
| 35 | متتبع الطابور الحي (`Live Queue`) | عميل | `/booking/live-queue` | `lib/features/live_queue/live_queue_tracker_screen.dart` | موقع العميل في الدور، عدد المنتظرين قبله، وقت الانتظار المتوقع، شارة التأخير، وتسجيل الوصول | P0 | أساسي (MVP) |
| 36 | تتبع الحلاق المنزلي *(م2)* | عميل | `/booking/home-tracking` | `lib/features/live_queue/home_service_tracking_screen.dart` | خريطة محاكاة بحركة الحلاق نحو منزل العميل مع `ETA` وأزرار محاكاة التقدم والمحادثة | P2 | أساسي (MVP) |
| 37 | إعادة جدولة الحجز | عميل | `/booking/reschedule` | `lib/features/live_queue/reschedule_booking_screen.dart` | اختيار يوم وفترة جديدة مناسبة للمدة وتحديث توقيت الحجز في الذاكرة | P1 | أساسي (MVP) |
| 38 | إلغاء الحجز | عميل | `/booking/cancel` | `lib/features/live_queue/cancel_booking_screen.dart` | توضيح سياسة الإلغاء المجاني قبل ساعتين، اختيار السبب، وتحديث الحالة إلى `ملغى` | P0 | أساسي (MVP) |
| 39 | التقييم والمراجعة الموثقة | عميل | `/booking/review` | `lib/features/live_queue/review_booking_screen.dart` | تقييم منفصل للصالون والحلاق للحجوزات المكتملة فقط ولمرة واحدة لكل حجز خلال 7 أيام | P0 | أساسي (MVP) |

### 6. حساب العميل والخدمات المساندة (`customer_profile`) — 9 شاشات
| # | اسم الشاشة | الدور | مسار التنقل (`Route`) | مسار الملف (`mobile/...`) | المحاكاة المنفذة | الأولوية | النطاق |
| :-: | :--- | :--- | :--- | :--- | :--- | :-: | :--- |
| 40 | الملف الشخصي للعميل | عميل | `/customer/profile` | `lib/features/customer_profile/customer_profile_screen.dart` | بيانات الحساب، عداد `No-Show`، ملخص النقاط، وروابط جميع أقسام الحساب والأرشيف | P0 | أساسي (MVP) |
| 41 | تعديل البيانات الشخصية | عميل | `/customer/profile/edit` | `lib/features/customer_profile/edit_profile_screen.dart` | تعديل الاسم والهاتف والبريد وحفظها فوراً في المتجر | P1 | أساسي (MVP) |
| 42 | العناوين المحفوظة | عميل | `/customer/addresses` | `lib/features/customer_profile/saved_addresses_screen.dart` | إضافة/تعديل/حذف/تعيين افتراضي مع منتقي موقع محاكى (`lat/lng`) على خريطة القاهرة | P0 | أساسي (MVP) |
| 43 | المحفظة وطرق الدفع *(م2)* | عميل | `/customer/wallet` | `lib/features/customer_profile/wallet_payments_screen.dart` | الرصيد، شحن محاكى، بطاقات محفوظة، إضافة بطاقة، وسجل العمليات | P1 | أساسي (MVP) |
| 44 | نقاط الولاء والكوبونات *(م2)* | عميل | `/customer/loyalty` | `lib/features/customer_profile/loyalty_coupons_screen.dart` | رصيد النقاط، استبدال النقاط بكوبون جديد، ونسخ الكوبونات المتاحة | P2 | أساسي (MVP) |
| 45 | المحادثة مع الحلاق/الصالون | عميل | `/customer/chat` | `lib/features/customer_profile/customer_chat_screen.dart` | إرسال رسائل فوري مع ردود سريعة ورد آلي محاكى بعد ثانية واحدة | P1 | أساسي (MVP) |
| 46 | الدعم الفني والشكاوى والأسئلة | عميل | `/customer/support` | `lib/features/customer_profile/support_help_screen.dart` | أسئلة شائعة قابلة للطي، فتح شكوى جديدة تظهر مباشرة لدى الأدمن، ومتابعة الشكاوى | P1 | أساسي (MVP) |
| 47 | الإعدادات | عميل | `/customer/settings` | `lib/features/customer_profile/settings_screen.dart` | تبديل الوضع الداكن/الفاتح، مفاتيح الإشعارات، اللغة، وحوار حذف الحساب المحاكى | P1 | أساسي (MVP) |
| 48 | عن التطبيق والشروط والخصوصية | مشترك | `/customer/about` | `lib/features/customer_profile/about_legal_screen.dart` | تبويبات تعريف بالتطبيق، شروط الاستخدام، وسياسة الخصوصية | P2 | أساسي (MVP) |

### 7. لوحة الحلاق / مقدم الخدمة (`barber_provider`) — 14 شاشة
| # | اسم الشاشة | الدور | مسار التنقل (`Route`) | مسار الملف (`mobile/...`) | المحاكاة المنفذة | الأولوية | النطاق |
| :-: | :--- | :--- | :--- | :--- | :--- | :-: | :--- |
| 49 | غلاف تنقل الحلاق (`Shell`) | حلاق | `/barber` | `lib/features/barber_provider/barber_shell_screen.dart` | شريط تنقل سفلي بين الرئيسية، الطلبات، الجدول، وحسابي | P0 | أساسي (MVP) |
| 50 | لوحة تحكم الحلاق | حلاق | `/barber/dashboard` | `lib/features/barber_provider/barber_dashboard_screen.dart` | زر متاح/غير متاح، إحصائيات اليوم، الحجز القادم، وزر **`تأخير +15 دقيقة`** | P0 | أساسي (MVP) |
| 51 | الطلبات الواردة | حلاق | `/barber/requests` | `lib/features/barber_provider/barber_requests_screen.dart` | طلبات `pending` بعداد مؤقت وزر قبول/رفض ينعكس فوراً لدى العميل | P0 | أساسي (MVP) |
| 52 | جدول المواعيد (يومي/أسبوعي) | حلاق | `/barber/schedule` | `lib/features/barber_provider/barber_schedule_screen.dart` | التبديل بين العرض اليومي والأسبوعي مع فترات الراحة وحالات الحجز | P0 | أساسي (MVP) |
| 53 | تفاصيل الحجز النشط | حلاق | `/barber/booking-details` | `lib/features/barber_provider/barber_active_booking_screen.dart` | معاينة `Style Brief` وملاحظات العميل، وتغيير الحالة (في الطريق/وصل/بدء/إنهاء/No-Show/+15د) | P0 | أساسي (MVP) |
| 54 | ماسح رمز `QR` *(محاكاة)* | حلاق | `/barber/qr-scanner` | `lib/features/barber_provider/barber_qr_scanner_screen.dart` | إطار كاميرا مرسوم بـ Flutter مع إدخال يدوي وزر محاكاة مسح تذكرة لتسجيل الوصول | P1 | أساسي (MVP) |
| 55 | إدارة الخدمات والأسعار | حلاق | `/barber/services` | `lib/features/barber_provider/barber_services_screen.dart` | إضافة/تعديل/حذف وتفعيل الخدمات والأسعار والمدد داخل الجلسة | P1 | أساسي (MVP) |
| 56 | مواعيد العمل والاستراحات | حلاق | `/barber/working-hours` | `lib/features/barber_provider/barber_working_hours_screen.dart` | جدول مستقل لكل يوم، فترات الراحة، أيام الإجازة، وإضافة إجازة جديدة | P0 | أساسي (MVP) |
| 57 | معرض الأعمال (`Portfolio`) | حلاق | `/barber/portfolio` | `lib/features/barber_provider/barber_portfolio_screen.dart` | عرض الأعمال، إضافة عمل جديد محاكى، معاينة، وحذف | P1 | أساسي (MVP) |
| 58 | الأرباح والتقارير والسحوبات | حلاق | `/barber/earnings` | `lib/features/barber_provider/barber_earnings_screen.dart` | فلاتر يومي/أسبوعي/شهري، رسم أعمدة مرسوم محلياً، طلب سحب محاكى، وسجل السحوبات | P1 | أساسي (MVP) |
| 59 | تقييمات الحلاق | حلاق | `/barber/reviews` | `lib/features/barber_provider/barber_reviews_screen.dart` | توزيع النجوم، تقييمات موثقة، وإمكانية إضافة رد محاكى | P1 | أساسي (MVP) |
| 60 | الملف الشخصي للحلاق | حلاق | `/barber/account` | `lib/features/barber_provider/barber_account_screen.dart` | البيانات المهنية، شارة التوثيق، وروابط الإدارة (الخدمات، الساعات، المعرض، الأرباح) | P1 | أساسي (MVP) |
| 61 | توثيق المستندات | حلاق | `/barber/verification` | `lib/features/barber_provider/barber_verification_screen.dart` | عرض حالة المستندات (الهوية/الشهادة/الترخيص) مع محاكاة رفع ملف وتحديث الحالة | P1 | أساسي (MVP) |
| 62 | المحادثة مع العميل | حلاق | `/barber/chat` | `lib/features/barber_provider/barber_chat_screen.dart` | محادثة متزامنة مع نفس خيط العميل مع رد آلي محاكى بعد ثانية | P1 | أساسي (MVP) |

### 8. لوحة صاحب الصالون ومدير المنصة (`shop_owner_admin`) — 15 شاشة
| # | اسم الشاشة | الدور | مسار التنقل (`Route`) | مسار الملف (`mobile/...`) | المحاكاة المنفذة | الأولوية | النطاق |
| :-: | :--- | :--- | :--- | :--- | :--- | :-: | :--- |
| 63 | غلاف تنقل صاحب الصالون (`Shell`) | صاحب صالون | `/owner` | `lib/features/shop_owner_admin/owner_shell_screen.dart` | شريط تنقل سفلي بين المؤشرات، الحجوزات، الفريق، والصالون | P0 | أساسي (MVP) |
| 64 | لوحة مؤشرات الصالون | صاحب صالون | `/owner/dashboard` | `lib/features/shop_owner_admin/owner_dashboard_screen.dart` | مؤشرات الإيراد والحجوزات والطابور، حالة الاشتراك، وروابط الإدارة | P0 | أساسي (MVP) |
| 65 | إدارة الفروع ومعلومات الصالون | صاحب صالون | `/owner/branches` | `lib/features/shop_owner_admin/owner_branches_screen.dart` | تعديل بيانات الصالون، إضافة/تعديل فرع، وتبديل حالة مفتوح/مغلق | P1 | أساسي (MVP) |
| 66 | إدارة فريق الحلاقين والعمولات | صاحب صالون | `/owner/team` | `lib/features/shop_owner_admin/owner_team_screen.dart` | عرض الحلاقين، تعديل نسبة العمولة، إرسال دعوة/إضافة حلاق جديد، وتبديل التفعيل | P0 | أساسي (MVP) |
| 67 | كتالوج الخدمات والعروض والكوبونات | صاحب صالون | `/owner/catalog` | `lib/features/shop_owner_admin/owner_catalog_offers_screen.dart` | 3 تبويبات (الخدمات/العروض/الكوبونات) مع إضافة/تعديل/حذف كاملة داخل الجلسة | P0 | أساسي (MVP) |
| 68 | جدول حجوزات الصالون | صاحب صالون | `/owner/bookings` | `lib/features/shop_owner_admin/owner_bookings_screen.dart` | تصفية حسب الحلاق أو الحالة مع أزرار قبول/إلغاء/تسجيل وصول للاستقبال | P0 | أساسي (MVP) |
| 69 | التقارير المالية للصالون | صاحب صالون | `/owner/finance` | `lib/features/shop_owner_admin/owner_finance_screen.dart` | إجمالي الدخل، عمولات الحلاقين، صافي الربح، ورسم بياني أسبوعي | P1 | أساسي (MVP) |
| 70 | متابعة التقييمات والشكاوى | صاحب صالون | `/owner/reviews` | `lib/features/shop_owner_admin/owner_reviews_complaints_screen.dart` | تبويبان للتقييمات الموثقة والشكاوى مع الرد وتحديث الحالة | P1 | أساسي (MVP) |
| 71 | اشتراك الصالون | صاحب صالون | `/owner/subscription` | `lib/features/shop_owner_admin/owner_subscription_screen.dart` | عرض الباقة وتاريخ الانتهاء وتبديل/تجديد الاشتراك محاكاة مع توضيح قاعدة البحث | P1 | أساسي (MVP) |
| 72 | غلاف تنقل مدير المنصة (`Shell`) *(م2)* | مدير المنصة | `/admin` | `lib/features/shop_owner_admin/admin_shell_screen.dart` | شريط تنقل سفلي بين النظرة العامة، الاعتمادات، الاشتراكات، والكتالوج | P2 | المرحلة الثانية |
| 73 | لوحة مدير المنصة *(م2)* | مدير المنصة | `/admin/dashboard` | `lib/features/shop_owner_admin/admin_dashboard_screen.dart` | مؤشرات المنصة، طلبات اعتماد الصالونات، الاشتراكات النشطة والمنتهية، والشكاوى | P2 | المرحلة الثانية |
| 74 | اعتماد الصالونات المشتركة *(م2)* | مدير المنصة | `/admin/approvals` | `lib/features/shop_owner_admin/admin_salon_approvals_screen.dart` | مراجعة طلبات انضمام الصالونات وقبولها أو رفضها فوراً | P2 | المرحلة الثانية |
| 75 | إدارة اشتراكات المنصة *(م2)* | مدير المنصة | `/admin/subscriptions` | `lib/features/shop_owner_admin/admin_subscriptions_screen.dart` | تفعيل/إيقاف/إنهاء اشتراك أي صالون وينعكس فوراً في نتائج بحث العميل | P2 | المرحلة الثانية |
| 76 | إدارة كتالوج القصات العام *(م2)* | مدير المنصة | `/admin/catalog` | `lib/features/shop_owner_admin/admin_global_catalog_screen.dart` | إضافة/تعديل/حذف قصات الكتالوج العام المرتبطة بشاشات العميل | P2 | المرحلة الثانية |
| 77 | مراجعة الشكاوى *(م2)* | مدير المنصة | `/admin/complaints` | `lib/features/shop_owner_admin/admin_complaints_screen.dart` | استعراض جميع شكاوى المنصة (بما فيها المرسلة من الدعم الفني) وحلّها أو تصعيدها | P2 | المرحلة الثانية |

### 9. الحالات المشتركة والنظام (`shared_states`) — 6 شاشات
| # | اسم الشاشة | الدور | مسار التنقل (`Route`) | مسار الملف (`mobile/...`) | المحاكاة المنفذة | الأولوية | النطاق |
| :-: | :--- | :--- | :--- | :--- | :--- | :-: | :--- |
| 78 | انقطاع الإنترنت | نظام | `/state/no-internet` | `lib/features/shared_states/no_internet_screen.dart` | زر إعادة المحاولة يعيد الحالة للوضع الطبيعي ويرجع للشاشة السابقة | P0 | أساسي (MVP) |
| 79 | وضع الصيانة | نظام | `/state/maintenance` | `lib/features/shared_states/maintenance_screen.dart` | رسالة الصيانة والوقت المتوقع وزر تحديث الحالة | P1 | أساسي (MVP) |
| 80 | تحديث إجباري | نظام | `/state/force-update` | `lib/features/shared_states/force_update_screen.dart` | مقارنة الإصدار الحالي بالمطلوب وزر محاكاة التحديث | P1 | أساسي (MVP) |
| 81 | انتهاء الجلسة | نظام | `/state/session-expired` | `lib/features/shared_states/session_expired_screen.dart` | تنبيه انتهاء التوكن وزر العودة لتسجيل الدخول | P0 | أساسي (MVP) |
| 82 | عدم وجود صلاحية | نظام | `/state/unauthorized` | `lib/features/shared_states/unauthorized_screen.dart` | توضيح الدور المطلوب وزر العودة لواجهة الدور الحالي | P1 | أساسي (MVP) |
| 83 | قيد الحجز لتكرار عدم الحضور | نظام | `/state/no-show-restricted` | `lib/features/shared_states/no_show_restricted_screen.dart` | عرض عداد `No-Show` (3/3)، التواصل مع الدعم، وزر محاكاة فك القيد للمعاينة | P1 | أساسي (MVP) |

---

## النوافذ المنبثقة (Modals / Bottom Sheets) المضمنة
- **منتقي العنوان السريع** (من الرئيسية) + **إضافة/تعديل عنوان مع خريطة القاهرة المصغرة** (من العناوين المحفوظة).
- **نافذة فلاتر البحث المتقدمة** (السعر، التقييم، المسافة، متاح اليوم، منزلي/صالون، التصنيف).
- **معاينة صور معرض أعمال الحلاق والقصات** بحجم مكبّر.
- **نافذة معالجة الدفع المحاكاة** (1.5 ثانية) + **تنبيه انتهاء قفل الموعد `HOLD` (5 دقائق)** + **تنبيه تعارض موعد (`Double-Booking`)**.
- **نماذج الإضافة/التعديل السريعة** للخدمات، العروض، الكوبونات، الفروع، دعوة الحلاقين، الشحن/السحب المالي، ورفع المستندات.
- **حوار تأكيد حذف الحساب / تسجيل الخروج / إعادة ضبط بيانات المحاكاة**.

---

## كيف يستفيد كل طالب من هذا الفهرس؟
- هذا الفهرس **استرشادي وليس قالباً جامداً**؛ يمكنك إعادة تنظيم الشاشات أو دمج بعض الخطوات أو تصميم تجربة مستخدم أفضل من وجهة نظرك، طالما تحقق المتطلبات الأساسية (`P0 / P1`) الموضحة في [barbergo_system_analysis.md](./barbergo_system_analysis.md).
- الشاشات المعلّمة بـ **`P0` و`P1`** تمثّل النطاق الأساسي المطلوب في كل نسخة من النسخ الـ 8.
- الشاشات المعلّمة بـ **`P2 / (م2)`** تمثّل مساحة تميّز وابتكار اختيارية لرفع تقييم نسختك.
