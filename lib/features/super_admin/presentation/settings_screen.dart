import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/theme_settings_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/organization_settings_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/user_security_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/admin_management_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Pengaturan',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMenuCard(
            context: context,
            title: 'Tema & Tampilan',
            subtitle: 'Atur warna utama aplikasi',
            icon: Icons.palette_outlined,
            color: Colors.purple,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ThemeSettingsScreen()));
            },
          ),
          const SizedBox(height: 12),
          _buildMenuCard(
            context: context,
            title: 'Informasi Organisasi',
            subtitle: 'Nama, alamat, logo, dll.',
            icon: Icons.business,
            color: Colors.blue,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const OrganizationSettingsScreen()));
            },
          ),
          const SizedBox(height: 12),
          _buildMenuCard(
            context: context,
            title: 'Keamanan User',
            subtitle: 'Reset password, blokir akun',
            icon: Icons.security,
            color: AppColors.warning,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const UserSecurityScreen()));
            },
          ),
          const SizedBox(height: 12),
          _buildMenuCard(
            context: context,
            title: 'Manajemen Super Admin',
            subtitle: 'Tambah dan atur admin',
            icon: Icons.admin_panel_settings,
            color: AppColors.primary,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminManagementScreen()));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

