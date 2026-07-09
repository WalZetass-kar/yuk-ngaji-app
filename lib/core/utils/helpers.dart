import 'package:flutter/material.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/constants/app_strings.dart';
import 'package:yuk_ngaji/core/widgets/app_button.dart';

class Helpers {
  Helpers._();

  static void showSnackBar(
    BuildContext context, {
    required String message,
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: AppColors.textOnPrimary,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.textOnPrimary),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  static Future<bool> showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Ya',
    String cancelText = 'Batal',
    bool isDestructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          AppButton(
            text: confirmText,
            isDestructive: isDestructive,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  static void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppColors.primary),
                SizedBox(height: 16),
                Text(AppStrings.loading),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void hideLoadingDialog(BuildContext context) {
    Navigator.of(context).pop();
  }

  static double calculateProgress(int current, int total) {
    if (total == 0) return 0;
    return (current / total).clamp(0.0, 1.0);
  }

  static String getProgressText(int current, int total) {
    final percent = (current / total * 100).toStringAsFixed(1);
    return '$percent%';
  }

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'selesai':
        return AppColors.success;
      case 'in_progress':
      case 'berlangsung':
        return AppColors.info;
      case 'pending':
      case 'pending':
        return AppColors.warning;
      case 'overdue':
      case 'terlambat':
        return AppColors.danger;
      case 'active':
      case 'aktif':
        return AppColors.success;
      case 'upcoming':
      case 'mendatang':
        return AppColors.info;
      default:
        return AppColors.textSecondary;
    }
  }

  static IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'selesai':
        return Icons.check_circle;
      case 'in_progress':
      case 'berlangsung':
        return Icons.play_circle;
      case 'pending':
        return Icons.schedule;
      case 'overdue':
      case 'terlambat':
        return Icons.warning;
      case 'active':
      case 'aktif':
        return Icons.check_circle;
      case 'upcoming':
      case 'mendatang':
        return Icons.schedule;
      default:
        return Icons.help_outline;
    }
  }

  static String getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppStrings.taskCompleted;
      case 'in_progress':
        return AppStrings.taskInProgress;
      case 'pending':
        return AppStrings.taskPending;
      case 'overdue':
        return AppStrings.taskOverdue;
      case 'active':
        return AppStrings.periodActive;
      case 'upcoming':
        return AppStrings.periodUpcoming;
      case 'draft':
        return AppStrings.announcementDraft;
      case 'published':
        return AppStrings.announcementPublished;
      default:
        return status;
    }
  }

  static IconData getRoleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'super_admin':
        return Icons.admin_panel_settings;
      case 'admin':
        return Icons.supervisor_account;
      case 'user':
      default:
        return Icons.person;
    }
  }

  static String getRoleText(String role) {
    switch (role.toLowerCase()) {
      case 'super_admin':
        return 'Super Admin';
      case 'admin':
        return 'Admin';
      case 'user':
      default:
        return 'Anggota';
    }
  }

  static void unfocusKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  static String getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  static Color getAvatarColor(String name) {
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.info,
      AppColors.warning,
      AppColors.danger,
      const Color(0xFF9C27B0),
      const Color(0xFF00BCD4),
      const Color(0xFFFF5722),
    ];
    final index = name.hashCode.abs() % colors.length;
    return colors[index];
  }

  static int calculateTotalPages(int fromPage, int toPage) {
    return toPage - fromPage + 1;
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return date.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
        date.isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  static bool isThisMonth(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }
}
