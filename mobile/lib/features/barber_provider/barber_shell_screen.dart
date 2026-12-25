import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../mock/models/app_models.dart';
import 'barber_account_screen.dart';
import 'barber_dashboard_screen.dart';
import 'barber_requests_screen.dart';
import 'barber_schedule_screen.dart';

class BarberShellScreen extends StatefulWidget {
  const BarberShellScreen({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<BarberShellScreen> createState() => _BarberShellScreenState();
}

class _BarberShellScreenState extends State<BarberShellScreen> {
  late int _index = widget.initialIndex.clamp(0, 3);

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final int pendingCount = store
        .bookingsForBarber(store.activeBarber.id)
        .where((Booking b) => b.status == BookingStatus.pending)
        .length;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          BarberDashboardScreen(
            onSwitchTab: (int i) => setState(() => _index = i),
          ),
          const BarberRequestsScreen(embedded: true),
          const BarberScheduleScreen(embedded: true),
          const BarberAccountScreen(embedded: true),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int i) => setState(() => _index = i),
        destinations: <NavigationDestination>[
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.inbox_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.inbox_rounded),
            ),
            label: 'الطلبات',
          ),
          const NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule_rounded),
            label: 'الجدول',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
