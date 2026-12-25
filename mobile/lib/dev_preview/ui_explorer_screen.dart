import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/state/app_store_scope.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/app_buttons_and_inputs.dart';
import '../core/widgets/status_badge.dart';
import '../mock/mock_app_store.dart';
import '../mock/models/app_models.dart';
import '../routing/app_routes.dart';
import 'screen_registry.dart';

/// أداة فهرس الشاشات المؤقتة (UI Explorer) — مستقلة داخل `lib/dev_preview/`.
class UiExplorerScreen extends StatefulWidget {
  const UiExplorerScreen({super.key});

  @override
  State<UiExplorerScreen> createState() => _UiExplorerScreenState();
}

class _UiExplorerScreenState extends State<UiExplorerScreen> {
  String _query = '';
  String _selectedRole = 'الكل';

  static const List<String> _roleFilters = <String>[
    'الكل',
    'مشترك',
    'عميل',
    'حلاق',
    'صاحب صالون',
    'مدير المنصة',
    'نظام',
  ];

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final ThemeData theme = Theme.of(context);
    final String q = _query.trim().toLowerCase();

    final List<ScreenRegistryEntry> filtered = kAllAppScreens.where((
      ScreenRegistryEntry e,
    ) {
      if (_selectedRole != 'الكل' && e.roleLabel != _selectedRole) return false;
      if (q.isEmpty) return true;
      return e.title.toLowerCase().contains(q) ||
          e.moduleLabel.toLowerCase().contains(q) ||
          e.route.toLowerCase().contains(q) ||
          e.filePath.toLowerCase().contains(q) ||
          e.scopeLabel.toLowerCase().contains(q);
    }).toList();

    final Map<String, List<ScreenRegistryEntry>> grouped =
        <String, List<ScreenRegistryEntry>>{};
    for (final ScreenRegistryEntry item in filtered) {
      grouped.putIfAbsent(item.moduleLabel, () => <ScreenRegistryEntry>[]).add(item);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('فهرس الشاشات (UI Explorer)'),
        actions: <Widget>[
          IconButton(
            tooltip: store.isDarkMode ? 'الوضع الفاتح' : 'الوضع الداكن',
            icon: Icon(
              store.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: store.toggleTheme,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          // لوحة التحكم السريعة
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.tune_rounded, color: AppColors.gold, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'مبدّل الدور وحالة الواجهة العالمي',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      StatusPill(
                        label: '${kAllAppScreens.length} شاشة',
                        color: AppColors.gold,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('الدور الحالي (ينقل فوراً للواجهة الرئيسية):',
                      style: theme.textTheme.bodySmall),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: UserRole.values.map((UserRole role) {
                      final bool active = store.currentRole == role;
                      return ChoiceChip(
                        avatar: Icon(role.icon, size: 16),
                        label: Text(role.labelAr),
                        selected: active,
                        onSelected: (_) {
                          store.setRole(role);
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            AppRoutes.homeRouteForRole(role),
                            (_) => false,
                          );
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text('حالة الواجهة العالمية (لاختبار الشاشات الرئيسية):',
                      style: theme.textTheme.bodySmall),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: UiPreviewState.values.map((UiPreviewState st) {
                      return ChoiceChip(
                        avatar: Icon(st.icon, size: 15),
                        label: Text(st.labelAr),
                        selected: store.previewState == st,
                        onSelected: (_) {
                          store.setPreviewState(st);
                          showAppSnackBar(
                            context,
                            'تم تفعيل حالة المعاينة: ${st.labelAr}',
                          );
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'عداد عدم الحضور (No-Show): ${store.customer.noShowCount}/${AppConfig.maxNoShowsBeforeRestriction}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final int next = (store.customer.noShowCount + 1) % 4;
                          store.setCustomerNoShowCount(next);
                        },
                        child: const Text('تغيير للاختبار'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: SecondaryButton(
                          label: 'إعادة ضبط البيانات',
                          icon: Icons.restart_alt_rounded,
                          color: AppColors.error,
                          onPressed: () {
                            store.resetMockData();
                            showAppSnackBar(
                              context,
                              'تمت إعادة ضبط جميع بيانات المحاكاة.',
                              isSuccess: true,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SecondaryButton(
                          label: store.isDarkMode ? 'فاتح' : 'داكن',
                          icon: store.isDarkMode
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          onPressed: store.toggleTheme,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'مفاتيح سريعة: OTP = 1234  •  كوبون 20% = BARBER20  •  كوبون 50 ج.م = CAIRO50',
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(
            hint: 'ابحث باسم الشاشة أو المسار أو الموديول...',
            prefixIcon: Icons.search_rounded,
            onChanged: (String v) => setState(() => _query = v),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _roleFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, int i) {
                final String r = _roleFilters[i];
                return ChoiceChip(
                  label: Text(r),
                  selected: _selectedRole == r,
                  onSelected: (_) => setState(() => _selectedRole = r),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          if (grouped.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Text('لا توجد شاشات مطابقة للبحث.')),
            )
          else
            for (final MapEntry<String, List<ScreenRegistryEntry>> entry
                in grouped.entries) ...<Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 8),
                child: SectionHeader(
                  title: entry.key,
                  subtitle: '${entry.value.length} شاشة',
                ),
              ),
              for (final ScreenRegistryEntry item in entry.value)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        // ضبط الدور تلقائياً إذا كانت الشاشة خاصة بدور محدد
                        if (item.roleLabel == 'حلاق') {
                          store.setRole(UserRole.barber);
                        } else if (item.roleLabel == 'صاحب صالون') {
                          store.setRole(UserRole.salonOwner);
                        } else if (item.roleLabel == 'مدير المنصة') {
                          store.setRole(UserRole.superAdmin);
                        } else if (item.roleLabel == 'عميل') {
                          store.setRole(UserRole.customer);
                        }
                        Navigator.of(context).pushReplacementNamed(item.route);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                StatusPill(
                                  label: item.priority,
                                  color: item.priority == 'P0'
                                      ? AppColors.error
                                      : item.priority == 'P1'
                                          ? AppColors.warning
                                          : AppColors.info,
                                  compact: true,
                                ),
                                if (item.isPhase2) ...<Widget>[
                                  const SizedBox(width: 4),
                                  const PhaseTwoBadge(),
                                ],
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: <Widget>[
                                StatusPill(
                                  label: item.roleLabel,
                                  color: AppColors.gold,
                                  compact: true,
                                ),
                                StatusPill(
                                  label: item.scopeLabel,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  compact: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                '${item.route}\n${item.filePath}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontFamily: 'monospace',
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
        ],
      ),
    );
  }
}
