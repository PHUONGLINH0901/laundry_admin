import 'package:flutter/material.dart';
import 'package:laundry_admin/src/core/constants/app_colors.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const String myFont = 'Pacifico';

    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
    
      selectedItemColor: AppColors.textPrimary, 
      
      unselectedItemColor: AppColors.primary, 
      
      showUnselectedLabels: true,
      
      selectedLabelStyle: const TextStyle(
        fontFamily: myFont,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
      
      unselectedLabelStyle: const TextStyle(
        fontFamily: myFont,
        fontSize: 11,
      ),
      
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_rounded), 
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart_rounded), 
          label: 'Đơn Hàng',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.local_laundry_service_rounded), 
          label: 'Dịch Vụ',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people_alt_rounded), 
          label: 'Người Dùng',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.storage_rounded), 
          label: 'Kho',
        ),
      ],
    );
  }
}