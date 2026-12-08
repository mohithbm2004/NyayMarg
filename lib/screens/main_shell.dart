import 'package:flutter/material.dart';
import 'dashboard/dashboard_screen.dart';
import 'courts/courts_screen.dart';
import 'jc/live_api_screen.dart';
import 'chat/chat_screen.dart';
import '../theme/app_theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      DashboardScreen(onTabChange: (i) => setState(() => _currentIndex = i)),
      const CourtsScreen(),
      const ChatScreen(),
      const LiveApiScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.pageBg,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          indicatorColor: AppColors.primary.withValues(alpha: 0.2),
          selectedIndex: _currentIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.secondary),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_balance_outlined),
              selectedIcon: Icon(Icons.account_balance_rounded, color: AppColors.secondary),
              label: 'Courts',
            ),
            NavigationDestination(
              icon: Icon(Icons.smart_toy_outlined),
              selectedIcon: Icon(Icons.smart_toy_rounded, color: AppColors.secondary),
              label: 'NyayMitra',
            ),
            NavigationDestination(
              icon: Icon(Icons.api_outlined),
              selectedIcon: Icon(Icons.api_rounded, color: AppColors.secondary),
              label: 'API',
            ),
          ],
        ),
      ),
    );
  }
}

