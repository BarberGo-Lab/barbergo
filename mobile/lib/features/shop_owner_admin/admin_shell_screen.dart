import 'package:material_ui/material_ui.dart';

import 'admin_dashboard_screen.dart';
import 'admin_global_catalog_screen.dart';
import 'admin_salon_approvals_screen.dart';
import 'admin_subscriptions_screen.dart';

class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  late int _index = widget.initialIndex.clamp(0, 3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          AdminDashboardScreen(
            onSwitchTab: (int i) => setState(() => _index = i),
          ),
          const AdminSalonApprovalsScreen(embedded: true),
          const AdminSubscriptionsScreen(embedded: true),
          const AdminGlobalCatalogScreen(embedded: true),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int i) => setState(() => _index = i),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: Icon(Icons.admin_panel_settings_rounded),
            label: 'المنصة',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_outlined),
            selectedIcon: Icon(Icons.verified_rounded),
            label: 'الاعتمادات',
          ),
          NavigationDestination(
            icon: Icon(Icons.card_membership_outlined),
            selectedIcon: Icon(Icons.card_membership_rounded),
            label: 'الاشتراكات',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style_rounded),
            label: 'الكتالوج',
          ),
        ],
      ),
    );
  }
}
