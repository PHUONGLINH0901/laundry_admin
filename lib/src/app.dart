import 'package:laundry_admin/src/features/auth_admin_screen.dart';
import 'package:flutter/material.dart';
import 'package:laundry_admin/src/core/theme/app_theme.dart'; 
import 'package:laundry_admin/src/router/app_routes.dart'; 

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laundry Admin',
      theme: AppTheme.lightTheme, 
      home: LoginAdminScreen(), 
      onGenerateRoute: AppRoutes.generateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}