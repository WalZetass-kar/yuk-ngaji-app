import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';
import 'package:yuk_ngaji/features/notifications/providers/notification_provider.dart';

class BottomNavWidget extends ConsumerWidget {
  final int currentIndex;
  final UserRole role;
  final ValueChanged<int> onTap;

  const BottomNavWidget({
    super.key,
    required this.currentIndex,
    required this.role,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = _getNavItems();
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isActive = currentIndex == index;
              final showBadge = item.hasBadge && (unreadCount.value ?? 0) > 0;

              return GestureDetector(
                onTap: () => onTap(index),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: isActive ? 16 : 8,
                    vertical: 8,
                  ),
                  decoration: isActive
                      ? BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        )
                      : null,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 24,
                            color: isActive
                                ? AppColors.bottomNavActive
                                : AppColors.bottomNavInactive,
                          ),
                          if (isActive) ...[
                            const SizedBox(width: 8),
                            Text(
                              item.label,
                              style: TextStyle(fontFamily: 'Poppins', 
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.bottomNavActive,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (showBadge)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              (unreadCount.value ?? 0) > 99 ? '99+' : '${unreadCount.value ?? 0}',
                              style: TextStyle(fontFamily: 'Poppins', 
                                fontSize: 9,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  List<_NavItem> _getNavItems() {
    switch (role) {
      case UserRole.user:
        return const [
          _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Beranda'),
          _NavItem(icon: Icons.assignment_outlined, activeIcon: Icons.assignment, label: 'Tugas'),
          _NavItem(icon: Icons.history_outlined, activeIcon: Icons.history, label: 'Riwayat'),
          _NavItem(icon: Icons.campaign_outlined, activeIcon: Icons.campaign, label: 'Pengumuman'),
          _NavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profil'),
        ];
      case UserRole.admin:
        return const [
          _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard'),
          _NavItem(icon: Icons.group_outlined, activeIcon: Icons.group, label: 'Anggota'),
          _NavItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications, label: 'Pengingat', hasBadge: true),
          _NavItem(icon: Icons.campaign_outlined, activeIcon: Icons.campaign, label: 'Pengumuman'),
          _NavItem(icon: Icons.manage_accounts_outlined, activeIcon: Icons.manage_accounts, label: 'Akun'),
        ];
      case UserRole.superAdmin:
        return const [
          _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Beranda'),
          _NavItem(icon: Icons.group_outlined, activeIcon: Icons.group, label: 'Anggota'),
          _NavItem(icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month, label: 'Periode'),
          _NavItem(icon: Icons.assessment_outlined, activeIcon: Icons.assessment, label: 'Laporan'),
          _NavItem(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Pengaturan'),
        ];
    }
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool hasBadge;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.hasBadge = false,
  });
}
