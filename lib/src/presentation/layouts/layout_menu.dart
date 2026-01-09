import 'package:flutter/material.dart';
import '../widgets/bottom_nav_bar.dart';
import '../screens/dashboard_admin_screen.dart';
import '../screens/orders_admin_screen.dart';
import '../screens/services_admin_screen.dart';
import '../screens/users_admin_screen.dart';
import '../screens/inventory_admin_screen.dart';

class AppScreenWithBottomNavBar extends StatefulWidget {
  const AppScreenWithBottomNavBar({super.key});

  @override
  State<AppScreenWithBottomNavBar> createState() => _AppScreenWithBottomNavBarState();
}

class _AppScreenWithBottomNavBarState extends State<AppScreenWithBottomNavBar> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    DashboardAdminScreen(),
    OrdersAdminScreen(),
    ServicesAdminScreen(),
    UsersAdminScreen(),
    InventoryAdminScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}