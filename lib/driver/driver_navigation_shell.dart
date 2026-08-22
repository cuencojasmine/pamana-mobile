import 'package:flutter/material.dart';

import 'driver_dashboard_page.dart';
import 'driver_profile_page.dart';
import 'driver_report_issue_page.dart';
import 'driver_trip_history_page.dart';

class DriverNavigationShell extends StatefulWidget {
  const DriverNavigationShell({super.key});

  @override
  State<DriverNavigationShell> createState() => _DriverNavigationShellState();
}

class _DriverNavigationShellState extends State<DriverNavigationShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DriverDashboardPage(),
    DriverTripHistoryPage(),
    DriverReportIssuePage(),
    DriverProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF0F382C),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.report_problem_outlined),
            activeIcon: Icon(Icons.report_problem),
            label: 'Report',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
