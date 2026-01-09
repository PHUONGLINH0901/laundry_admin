
import 'package:flutter/material.dart';
import 'package:laundry_admin/src/presentation/screens/dashboard_admin_screen.dart';
import 'package:laundry_admin/src/presentation/screens/orders_admin_screen.dart';
import 'package:laundry_admin/src/presentation/screens/services_admin_screen.dart';
import 'package:laundry_admin/src/presentation/screens/users_admin_screen.dart';
import 'package:laundry_admin/src/presentation/screens/inventory_admin_screen.dart';
import 'package:laundry_admin/src/router/route_names.dart';
import 'package:laundry_admin/src/features/auth_admin_screen.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.login:
        return MaterialPageRoute(builder: (_) => LoginAdminScreen());
      case RouteNames.dashboard:
        return MaterialPageRoute(builder: (_) => DashboardAdminScreen());
      case RouteNames.orders:
        return MaterialPageRoute(builder: (_) => OrdersAdminScreen()); 
      case RouteNames.services:
        return MaterialPageRoute(builder: (_) => ServicesAdminScreen());
      case RouteNames.users:
        return MaterialPageRoute(builder: (_) => UsersAdminScreen());
      case RouteNames.inventory:
        return MaterialPageRoute(builder: (_) => InventoryAdminScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
