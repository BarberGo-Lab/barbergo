import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_buttons_and_inputs.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../core/widgets/status_badge.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key, this.onSwitchTab});
  final ValueChanged<int>? onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final int pendingApprovals = store.allSalons
        .where((Salon s) => s.approvalStatus == ApprovalStatus.pending)
        .length;
    final int activeSubs = store.allSalons
        .where((Salon s) => s.subscriptionStatus == SubscriptionStatus.active)
        .length;
    final int openComplaints = store.complaints
        .where((ComplaintTicket c) => c.status != ComplaintStatus.resolved)
        .length;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: onSwitchTab == null,
        title: const Row(
          children: <Widget>[
            Flexible(
              child: Text('لوحة مدير المنصة', overflow: TextOverflow.ellipsis),
            ),
            SizedBox(width: 8),
            PhaseTwoBadge(),
          ],
        ),
      ),
      body: StateViewWrapper(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: <Widget>[
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.25,
              children: <Widget>[
                MetricStatCard(
                  label: 'طلبات اعتماد معلّقة',
                  value: '$pendingApprovals',
                  icon: Icons.pending_actions_rounded,
                  accent: AppColors.warning,
                  onTap: () => onSwitchTab != null
                      ? onSwitchTab!(1)
                      : Navigator.of(context)
                          .pushNamed(AppRoutes.adminApprovals),
                ),
                MetricStatCard(
                  label: 'اشتراكات نشطة',
                  value: '$activeSubs / ${store.allSalons.length}',
                  icon: Icons.card_membership_rounded,
                  accent: AppColors.success,
                  onTap: () => onSwitchTab != null
                      ? onSwitchTab!(2)
                      : Navigator.of(context)
                          .pushNamed(AppRoutes.adminSubscriptions),
                ),
                MetricStatCard(
                  label: 'قصات الكتالوج العام',
                  value: '${store.catalogStyles.length}',
                  icon: Icons.style_rounded,
                  accent: AppColors.gold,
                  onTap: () => onSwitchTab != null
                      ? onSwitchTab!(3)
                      : Navigator.of(context).pushNamed(AppRoutes.adminCatalog),
                ),
                MetricStatCard(
                  label: 'شكاوى مفتوحة',
                  value: '$openComplaints',
                  icon: Icons.report_problem_outlined,
                  accent: AppColors.error,
                  onTap: () => Navigator.of(context)
                      .pushNamed(AppRoutes.adminComplaints),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const SectionHeader(title: 'أدوات الإدارة العليا'),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: <Widget>[
                  ListTile(
                    leading: const Icon(Icons.report_gmailerrorred_outlined,
                        color: AppColors.error),
                    title: const Text('مراجعة الشكاوى والنزاعات'),
                    subtitle: Text('$openComplaints شكوى بانتظار الإغلاق'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.adminComplaints),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.verified_outlined,
                        color: AppColors.gold),
                    title: const Text('اعتماد الصالونات المشتركة'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.adminApprovals),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(Icons.card_membership_outlined,
                        color: AppColors.gold),
                    title: const Text('إدارة اشتراكات الصالونات'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.adminSubscriptions),
                  ),
                  const Divider(indent: 56),
                  ListTile(
                    leading:
                        const Icon(Icons.style_outlined, color: AppColors.gold),
                    title: const Text('إدارة كتالوج القصات العام'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.adminCatalog),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
