import 'package:flutter/material.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/periods_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/members_screen.dart';
import 'package:yuk_ngaji/features/reports/presentation/reports_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/settings_screen.dart';
import 'package:yuk_ngaji/features/dashboard/presentation/super_admin_dashboard.dart';
import 'package:yuk_ngaji/features/monitoring/presentation/monitoring_screen.dart';

class SuperAdminShell extends StatefulWidget {
  const SuperAdminShell({super.key});

  @override
  State<SuperAdminShell> createState() => _SuperAdminShellState();
}

class _SuperAdminShellState extends State<SuperAdminShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const SuperAdminDashboard(),
    const MonitoringScreen(),
    const MembersScreen(),
    const PeriodsScreen(),
    const ReportsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        backgroundColor: AppColors.background,
        elevation: 8,
        shadowColor: AppColors.shadow,
        indicatorColor: AppColors.surfaceVariant,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: AppColors.bottomNavInactive),
            selectedIcon: Icon(Icons.home, color: AppColors.bottomNavActive),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.monitor_heart_outlined, color: AppColors.bottomNavInactive),
            selectedIcon: Icon(Icons.monitor_heart, color: AppColors.bottomNavActive),
            label: 'Monitoring',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline, color: AppColors.bottomNavInactive),
            selectedIcon: Icon(Icons.people, color: AppColors.bottomNavActive),
            label: 'Anggota',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined,
                color: AppColors.bottomNavInactive),
            selectedIcon: Icon(Icons.calendar_today,
                color: AppColors.bottomNavActive),
            label: 'Periode',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined,
                color: AppColors.bottomNavInactive),
            selectedIcon:
                Icon(Icons.bar_chart, color: AppColors.bottomNavActive),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined,
                color: AppColors.bottomNavInactive),
            selectedIcon:
                Icon(Icons.settings, color: AppColors.bottomNavActive),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
