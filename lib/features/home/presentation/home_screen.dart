import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yuk_ngaji/features/home/presentation/widgets/bottom_nav_widget.dart';
import 'package:yuk_ngaji/features/auth/providers/auth_provider.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';
import 'package:yuk_ngaji/core/services/realtime_notification_service.dart';
import 'package:yuk_ngaji/features/dashboard/presentation/user_dashboard.dart';
import 'package:yuk_ngaji/features/dashboard/presentation/admin_dashboard.dart';
import 'package:yuk_ngaji/features/dashboard/presentation/super_admin_dashboard.dart';
import 'package:yuk_ngaji/features/tasks/presentation/tasks_screen.dart';
import 'package:yuk_ngaji/features/history/presentation/history_screen.dart';
import 'package:yuk_ngaji/features/announcements/presentation/announcements_screen.dart';
import 'package:yuk_ngaji/features/profile/presentation/profile_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/members_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/periods_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/settings_screen.dart';
import 'package:yuk_ngaji/features/reports/presentation/reports_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final Widget child;

  const HomeScreen({super.key, required this.child});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  String? _lastSubscribedUserId;

  @override
  void initState() {
    super.initState();
    _subscribeToNotifications();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _subscribeToNotifications();
  }

  void _subscribeToNotifications() {
    final user = ref.read(currentUserProvider);
    if (user != null && user.id != _lastSubscribedUserId) {
      _lastSubscribedUserId = user.id;
      RealtimeNotificationService().subscribe(user.id);
    }
  }

  int _getNavIndex(String location) {
    if (location == '/') return 0;
    if (location.startsWith('/tugas')) return 1;
    if (location.startsWith('/riwayat')) return 2;
    if (location.startsWith('/pengumuman')) return 3;
    if (location.startsWith('/profil')) return 4;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/anggota')) return 1;
    if (location.startsWith('/pengingat')) return 2;
    if (location.startsWith('/akun')) return 4;
    if (location.startsWith('/periode')) return 2;
    if (location.startsWith('/laporan')) return 3;
    if (location.startsWith('/pengaturan')) return 4;
    return 0;
  }

  void _onTabTapped(int index, UserRole role) {
    setState(() {
      _currentIndex = index;
    });

    String path;
    switch (role) {
      case UserRole.user:
        path = _getUserPath(index);
        break;
      case UserRole.admin:
        path = _getAdminPath(index);
        break;
      case UserRole.superAdmin:
        path = _getSuperAdminPath(index);
        break;
    }
    context.go(path);
  }

  String _getUserPath(int index) {
    switch (index) {
      case 0:
        return '/';
      case 1:
        return '/tugas';
      case 2:
        return '/riwayat';
      case 3:
        return '/pengumuman';
      case 4:
        return '/profil';
      default:
        return '/';
    }
  }

  String _getAdminPath(int index) {
    switch (index) {
      case 0:
        return '/dashboard';
      case 1:
        return '/anggota';
      case 2:
        return '/pengingat';
      case 3:
        return '/pengumuman';
      case 4:
        return '/akun';
      default:
        return '/dashboard';
    }
  }

  String _getSuperAdminPath(int index) {
    switch (index) {
      case 0:
        return '/';
      case 1:
        return '/anggota';
      case 2:
        return '/periode';
      case 3:
        return '/laporan';
      case 4:
        return '/pengaturan';
      default:
        return '/';
    }
  }

  Widget _getDashboardContent(UserRole role) {
    switch (role) {
      case UserRole.user:
        return const UserDashboard();
      case UserRole.admin:
        return const AdminDashboard();
      case UserRole.superAdmin:
        return const SuperAdminDashboard();
    }
  }

  Widget _getContentForIndex(int index, UserRole role) {
    if (index == 0) {
      return _getDashboardContent(role);
    }

    if (role == UserRole.user) {
      switch (index) {
        case 1:
          return const TasksScreen();
        case 2:
          return const HistoryScreen();
        case 3:
          return const AnnouncementsScreen();
        case 4:
          return const ProfileScreen();
        default:
          return _getDashboardContent(role);
      }
    }

    if (role == UserRole.superAdmin) {
      switch (index) {
        case 1:
          return const MembersScreen();
        case 2:
          return const PeriodsScreen();
        case 3:
          return const ReportsScreen();
        case 4:
          return const SettingsScreen();
        default:
          return _getDashboardContent(role);
      }
    }
    
    // For Admin role
    if (role == UserRole.admin) {
      switch (index) {
        case 1:
          return const MembersScreen(); // Assuming admin uses the same member list screen
        case 2:
          return const Center(child: Text('Pengingat (Dalam Pengembangan)'));
        case 3:
          return const AnnouncementsScreen();
        case 4:
          return const ProfileScreen();
        default:
          return _getDashboardContent(role);
      }
    }

    return _getDashboardContent(role);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final location = GoRouterState.of(context).matchedLocation;
    _currentIndex = _getNavIndex(location);

    final role = user?.role ?? UserRole.user;
    return Scaffold(
      body: _getContentForIndex(_currentIndex, role),
      bottomNavigationBar: BottomNavWidget(
        currentIndex: _currentIndex,
        role: role,
        onTap: (index) => _onTabTapped(index, role),
      ),
    );
  }
}
