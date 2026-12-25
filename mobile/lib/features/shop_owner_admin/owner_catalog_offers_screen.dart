import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';

class OwnerCatalogOffersScreen extends StatelessWidget {
  const OwnerCatalogOffersScreen({super.key});

  Future<void> _addService(BuildContext context, MockAppStore store) async {
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController priceCtrl = TextEditingController(text: '160');
    final TextEditingController durCtrl = TextEditingController(text: '30');
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('إضافة خدمة للصالون'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppTextField(controller: nameCtrl, label: 'اسم الخدمة'),
            const SizedBox(height: 10),
            AppTextField(
                controller: priceCtrl,
                label: 'السعر (ج.م)',
                keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            AppTextField(
                controller: durCtrl,
                label: 'المدة (دقيقة)',
                keyboardType: TextInputType.number),
          ],
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              store.saveService(
                BarberService(
                  id: '',
                  salonId: store.ownerSalon.id,
                  name: nameCtrl.text.trim(),
                  description: 'خدمة مضافة من لوحة صاحب الصالون.',
                  category: 'قص شعر',
                  price: int.tryParse(priceCtrl.text) ?? 160,
                  durationMinutes: int.tryParse(durCtrl.text) ?? 30,
                ),
                isNew: true,
              );
              Navigator.pop(ctx);
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  Future<void> _addOffer(BuildContext context, MockAppStore store) async {
    final TextEditingController titleCtrl = TextEditingController();
    final TextEditingController codeCtrl = TextEditingController(text: 'VIP15');
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('إضافة عرض ترويجي'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppTextField(controller: titleCtrl, label: 'عنوان العرض'),
            const SizedBox(height: 10),
            AppTextField(
              controller: codeCtrl,
              label: 'كود الكوبون المرتبط',
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              store.saveOffer(
                PromoOffer(
                  id: '',
                  salonId: store.ownerSalon.id,
                  title: titleCtrl.text.trim(),
                  subtitle: 'عرض خاص سارٍ على الحجوزات الجديدة.',
                  badge: 'عرض جديد',
                  couponCode: codeCtrl.text.trim().toUpperCase(),
                  paletteIndex: store.allOffers.length,
                  validUntilLabel: 'سارٍ لمدة أسبوعين',
                ),
                isNew: true,
              );
              Navigator.pop(ctx);
            },
            child: const Text('نشر العرض'),
          ),
        ],
      ),
    );
  }

  Future<void> _addCoupon(BuildContext context, MockAppStore store) async {
    final TextEditingController codeCtrl = TextEditingController(text: 'NASR15');
    final TextEditingController valCtrl = TextEditingController(text: '15');
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('إنشاء كوبون خصم'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppTextField(
              controller: codeCtrl,
              label: 'كود الكوبون',
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: valCtrl,
              label: 'نسبة الخصم (%)',
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (codeCtrl.text.trim().isEmpty) return;
              final int val = int.tryParse(valCtrl.text) ?? 15;
              store.saveCoupon(
                Coupon(
                  id: '',
                  code: codeCtrl.text.trim().toUpperCase(),
                  title: 'خصم $val%',
                  description: 'كوبون منشأ من لوحة صاحب الصالون.',
                  isPercent: true,
                  value: val,
                  minOrder: 0,
                  expiryLabel: 'نهاية الشهر',
                ),
                isNew: true,
              );
              Navigator.pop(ctx);
            },
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<BarberService> services =
        store.servicesForSalon(store.ownerSalon.id, activeOnly: false);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الخدمات والعروض والكوبونات'),
          bottom: const TabBar(
            tabs: <Tab>[
              Tab(text: 'الخدمات'),
              Tab(text: 'العروض'),
              Tab(text: 'الكوبونات'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                PrimaryButton(
                  label: 'إضافة خدمة جديدة',
                  icon: Icons.add_rounded,
                  goldAccent: true,
                  onPressed: () => _addService(context, store),
                ),
                const SizedBox(height: 12),
                for (final BarberService s in services)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ServiceCard(
                      service: s,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.error),
                        onPressed: () => store.deleteService(s.id),
                      ),
                    ),
                  ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                PrimaryButton(
                  label: 'إضافة عرض جديد',
                  icon: Icons.add_rounded,
                  goldAccent: true,
                  onPressed: () => _addOffer(context, store),
                ),
                const SizedBox(height: 12),
                for (final PromoOffer o in store.allOffers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        title: Text(o.title),
                        subtitle: Text('${o.badge} • كود: ${o.couponCode}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AppColors.error),
                          onPressed: () => store.deleteOffer(o.id),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                PrimaryButton(
                  label: 'إنشاء كوبون جديد',
                  icon: Icons.add_rounded,
                  goldAccent: true,
                  onPressed: () => _addCoupon(context, store),
                ),
                const SizedBox(height: 12),
                for (final Coupon c in store.allCoupons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        title: Text(c.code,
                            style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w900)),
                        subtitle: Text(c.title),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            StatusPill(
                              label: c.isActive ? 'نشط' : 'متوقف',
                              color: c.isActive
                                  ? AppColors.success
                                  : AppColors.statusNoShow,
                              compact: true,
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: AppColors.error),
                              onPressed: () => store.deleteCoupon(c.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
