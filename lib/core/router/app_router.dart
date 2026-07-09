import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';
import 'package:yuk_ngaji/core/services/auth_service.dart';
import 'package:yuk_ngaji/features/splash/presentation/splash_screen.dart';
import 'package:yuk_ngaji/features/auth/presentation/login_screen.dart';
import 'package:yuk_ngaji/features/auth/presentation/register_screen.dart';
import 'package:yuk_ngaji/features/home/presentation/home_screen.dart';
import 'package:yuk_ngaji/features/tasks/presentation/task_detail_screen.dart';
import 'package:yuk_ngaji/features/profile/presentation/edit_profile_screen.dart';
import 'package:yuk_ngaji/features/notifications/presentation/notification_history_screen.dart';
import 'package:yuk_ngaji/features/search/presentation/global_search_screen.dart';
import 'package:yuk_ngaji/features/leaderboard/presentation/leaderboard_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authService = ref.watch(authServiceProvider);

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isAuthenticated = authService.isAuthenticated;
      final userRole = authService.currentUserRole;
      final location = state.matchedLocation;

      if (location == '/splash') {
        if (isAuthenticated) {
          authService.checkPendingRegistration();
          return _getHomeRoute(userRole);
        }
        return '/login';
      }

      if (!isAuthenticated && location != '/login' && location != '/register') {
        return '/login';
      }

      if (isAuthenticated && (location == '/login' || location == '/register')) {
        authService.checkPendingRegistration();
        return _getHomeRoute(userRole);
      }

      if (isAuthenticated) {
        if (location.startsWith('/admin') &&
            userRole != UserRole.admin &&
            userRole != UserRole.superAdmin) {
          return _getHomeRoute(userRole);
        }
        if (location.startsWith('/super-admin') &&
            userRole != UserRole.superAdmin) {
          return _getHomeRoute(userRole);
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => HomeScreen(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/tugas',
            name: 'tasks',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/tugas/detail',
            name: 'taskDetail',
            builder: (context, state) => const TaskDetailScreen(),
          ),
          GoRoute(
            path: '/riwayat',
            name: 'history',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/pengumuman',
            name: 'announcements',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/profil',
            name: 'profile',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/profil/edit',
            name: 'editProfile',
            builder: (context, state) => const EditProfileScreen(),
          ),
          GoRoute(
            path: '/notifikasi',
            name: 'notifications',
            builder: (context, state) => const NotificationHistoryScreen(),
          ),
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/anggota',
            name: 'members',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/pengingat',
            name: 'reminders',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/akun',
            name: 'accounts',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/periode',
            name: 'periods',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/laporan',
            name: 'reports',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/pengaturan',
            name: 'settings',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/search',
            name: 'globalSearch',
            builder: (context, state) => const GlobalSearchScreen(),
          ),
          GoRoute(
            path: '/leaderboard',
            name: 'leaderboard',
            builder: (context, state) => const LeaderboardScreen(),
          ),
        ],
      ),
    ],
  );
});

String _getHomeRoute(UserRole? role) {
  switch (role) {
    case UserRole.superAdmin:
      return '/';
    case UserRole.admin:
      return '/';
    case UserRole.user:
    default:
      return '/';
  }
}
