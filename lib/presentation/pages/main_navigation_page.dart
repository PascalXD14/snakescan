import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'home_scan_page.dart';
import 'history_page.dart';
import 'education_page.dart';
import 'emergency_help_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  void _navigateToIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScanPage(
        onNavigateToHistory: () => _navigateToIndex(1),
        onNavigateToEducation: () => _navigateToIndex(2),
        onNavigateToHelp: () => _navigateToIndex(3),
      ),
      const HistoryPage(),
      const EducationPage(),
      const EmergencyHelpPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.lightSurface,
          border: Border(
            top: BorderSide(color: AppTheme.lightBorder, width: 1),
          ),
        ),
        child: NavigationBar(
          height: 68,
          elevation: 0,
          selectedIndex: _currentIndex,
          onDestinationSelected: _navigateToIndex,
          backgroundColor: AppTheme.lightSurface,
          indicatorColor: AppTheme.primaryGreen.withValues(alpha: 0.14),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.qr_code_scanner_rounded),
              selectedIcon: Icon(Icons.qr_code_scanner_rounded),
              label: 'Scan',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_rounded),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories_rounded),
              label: 'Edukasi',
            ),
            NavigationDestination(
              icon: Icon(Icons.emergency_outlined),
              selectedIcon: Icon(Icons.emergency_rounded),
              label: 'Bantuan',
            ),
          ],
        ),
      ),
    );
  }
}
