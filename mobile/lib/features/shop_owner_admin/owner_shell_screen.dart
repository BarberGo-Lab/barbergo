import 'package:material_ui/material_ui.dart';

import 'owner_bookings_screen.dart';
import 'owner_branches_screen.dart';
import 'owner_dashboard_screen.dart';
import 'owner_team_screen.dart';

class OwnerShellScreen extends StatefulWidget {
  const OwnerShellScreen({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<OwnerShellScreen> createState() => _OwnerShellScreenState();
}

class _OwnerShellScreenState extends State<OwnerShellScreen> {
  late int _index = widget.initialIndex.clamp(0, 3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          OwnerDashboardScreen(
            onSwitchTab: (int i) => setState(() => _index = i),
          ),
          const OwnerBookingsScreen(embedded: true),
          const OwnerTeamScreen(embedded: true),
          const OwnerBranchesScreen(embedded: true),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int i) => setState(() => _index = i),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'المؤشرات',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'الحجوزات',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'الفريق',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'الصالون',
          ),
        ],
      ),
    );
  }
}
