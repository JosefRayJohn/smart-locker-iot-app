import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/menu_drawer.dart';

import 'home_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  // 🔥 TAB SWITCH FUNCTION
  void switchTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bodyDark,

      // 🔥 DRAWER
      endDrawer: MenuDrawer(onSelectTab: switchTab),

      // 🔥 IMPORTANT: Builder FIXES drawer opening
      body: Builder(
        builder: (context) {
          return SafeArea(
            child: Column(
              children: [
                // 🔥 CURRENT SCREEN
                Expanded(
                  child: _getScreen(context),
                ),

                // 🔥 BOTTOM NAV (UNCHANGED UI)
                Container(
                  height: 70,
                  decoration: const BoxDecoration(
                    color: AppColors.headerBlue,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavItem(Icons.home, 'Home', 0),
                      _buildNavItem(Icons.history, 'History', 1),
                      _buildNavItem(Icons.person, 'Profile', 2),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 🔥 THIS FIXES MENU BUTTON (VERY IMPORTANT)
  Widget _getScreen(BuildContext context) {
    return [
      HomeScreenContent(
        onMenuTap: () => Scaffold.of(context).openEndDrawer(),
      ),
      HistoryScreenContent(
        onMenuTap: () => Scaffold.of(context).openEndDrawer(),
      ),
      ProfileScreenContent(
        onMenuTap: () => Scaffold.of(context).openEndDrawer(),
      ),
    ][_selectedIndex];
  }

  // 🔥 NAV ITEM
  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => switchTab(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.bodyDark),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: AppColors.bodyDark),
            ),
          ],
        ),
      ),
    );
  }
}