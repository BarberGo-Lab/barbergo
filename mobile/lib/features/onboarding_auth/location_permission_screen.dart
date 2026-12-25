import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/mock_artwork.dart';
import '../../routing/app_routes.dart';

class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({super.key});

  void _finish(BuildContext context, {String? district}) {
    final store = AppStoreScope.read(context);
    store.grantLocation(district: district);
    showAppSnackBar(
      context,
      district == null
          ? 'تم تفعيل الموقع الجغرافي (مدينة نصر، القاهرة).'
          : 'تم اختيار منطقة $district.',
      isSuccess: true,
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.customerShell,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('تحديد موقعك')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) =>
              SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 40).clamp(0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    children: <Widget>[
              MockCairoMap(
                height: 220,
                borderRadius: BorderRadius.circular(24),
                salons: AppStoreScope.of(context).searchableSalons.take(3).toList(),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.my_location_rounded,
                  size: 30,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'اسمح لنا بالوصول إلى موقعك',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'نستخدم موقعك لترتيب أقرب الصالونات المشتركة وحساب المسافة بالكيلومتر بدقة (محاكاة محلية).',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
                    ],
                  ),
                  Column(
                    children: <Widget>[
              PrimaryButton(
                label: 'السماح بتحديد الموقع تلقائياً',
                icon: Icons.gps_fixed_rounded,
                onPressed: () => _finish(context),
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                label: 'اختيار الحي يدوياً',
                icon: Icons.location_on_outlined,
                onPressed: () async {
                  final String? picked = await showModalBottomSheet<String>(
                    context: context,
                    builder: (BuildContext ctx) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <String>[
                          'مدينة نصر',
                          'مصر الجديدة',
                          'المعادي',
                        ]
                            .map(
                              (String d) => ListTile(
                                leading: const Icon(Icons.place_outlined),
                                title: Text(d),
                                onTap: () => Navigator.pop(ctx, d),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  );
                  if (picked != null && context.mounted) {
                    _finish(context, district: picked);
                  }
                },
              ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
