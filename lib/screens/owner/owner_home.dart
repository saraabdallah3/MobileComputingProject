import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import 'categories_screen.dart';
import 'equipment_list_screen.dart';
import 'report_screen.dart';
import 'returns_screen.dart';

class OwnerHome extends StatefulWidget {
  const OwnerHome({super.key});

  @override
  State<OwnerHome> createState() => _OwnerHomeState();
}

class _OwnerHomeState extends State<OwnerHome> {
  static const _titles = ['Equipment', 'Categories', 'Returns', 'Report'];
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    // Only the visible tab is built, so each one has its own add button.
    final body = switch (_tab) {
      0 => const EquipmentListScreen(),
      1 => const CategoriesScreen(),
      2 => const ReturnsScreen(),
      _ => const ReportScreen(),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text('Owner: ${_titles[_tab]}'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: AuthService().signOut,
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2),
            label: 'Equipment',
          ),
          NavigationDestination(
            icon: Icon(Icons.category),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_return),
            label: 'Returns',
          ),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Report'),
        ],
      ),
    );
  }
}
