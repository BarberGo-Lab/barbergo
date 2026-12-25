import 'package:material_ui/material_ui.dart';

import '../customer_profile/customer_profile_screen.dart';
import '../live_queue/my_bookings_screen.dart';
import '../style_catalog/style_catalog_screen.dart';
import 'customer_home_screen.dart';

class CustomerShellScreen extends StatefulWidget {
  const CustomerShellScreen({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<CustomerShellScreen> createState() => _CustomerShellScreenState();
}

class _CustomerShellScreenState extends State<CustomerShellScreen> {
  late int _index = widget.initialIndex.clamp(0, 3);

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      CustomerHomeScreen(
        onSwitchTab: (int i) => setState(() => _index = i),
      ),
      const StyleCatalogScreen(embedded: true),
      const MyBookingsScreen(embedded: true),
      const CustomerProfileScreen(embedded: true),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int i) => setState(() => _index = i),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style_rounded),
            label: 'الكتالوج',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'حجوزاتي',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
