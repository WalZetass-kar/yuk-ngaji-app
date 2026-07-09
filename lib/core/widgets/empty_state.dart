import 'package:flutter/material.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/constants/app_strings.dart';
import 'package:yuk_ngaji/core/widgets/app_button.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionText;
  final VoidCallback? onAction;
  final double? iconSize;
  final Color? iconColor;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionText,
    this.onAction,
    this.iconSize,
    this.iconColor,
  });

  factory EmptyState.noData({
    String? message,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      icon: Icons.inbox_outlined,
      title: AppStrings.empty,
      message: message ?? 'Belum ada data yang tersedia',
      actionText: actionText,
      onAction: onAction,
    );
  }

  factory EmptyState.noTasks({
    String? actionText,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      icon: Icons.task_alt,
      title: AppStrings.taskTab,
      message: 'Belum ada tugas yang diberikan',
      actionText: actionText,
      onAction: onAction,
    );
  }

  factory EmptyState.noAnnouncements({
    String? actionText,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      icon: Icons.campaign_outlined,
      title: AppStrings.announcements,
      message: 'Belum ada pengumuman terbaru',
      actionText: actionText,
      onAction: onAction,
    );
  }

  factory EmptyState.noMembers({
    String? actionText,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      icon: Icons.people_outline,
      title: AppStrings.membersTab,
      message: 'Belum ada anggota yang terdaftar',
      actionText: actionText,
      onAction: onAction,
    );
  }

  factory EmptyState.noNotifications({
    String? actionText,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      icon: Icons.notifications_none,
      title: AppStrings.notifikasi,
      message: AppStrings.belumAdaNotifikasi,
      actionText: actionText,
      onAction: onAction,
    );
  }

  factory EmptyState.noHistory({
    String? actionText,
    VoidCallback? onAction,
  }) {
    return EmptyState(
      icon: Icons.history,
      title: AppStrings.historyTab,
      message: 'Belum ada riwayat bacaan',
      actionText: actionText,
      onAction: onAction,
    );
  }

  factory EmptyState.noSearchResults({
    String? query,
  }) {
    return EmptyState(
      icon: Icons.search_off,
      title: 'Tidak Ditemukan',
      message: query != null
          ? 'Tidak ada hasil untuk "$query"'
          : 'Tidak ada hasil yang cocok',
    );
  }

  factory EmptyState.noInternet({
    VoidCallback? onRetry,
  }) {
    return EmptyState(
      icon: Icons.wifi_off,
      title: 'Tidak Ada Koneksi Internet',
      message: 'Periksa koneksi internet Anda',
      actionText: AppStrings.retry,
      onAction: onRetry,
      iconColor: AppColors.warning,
    );
  }

  factory EmptyState.error({
    String? message,
    VoidCallback? onRetry,
  }) {
    return EmptyState(
      icon: Icons.error_outline,
      title: AppStrings.error,
      message: message ?? 'Terjadi kesalahan',
      actionText: AppStrings.retry,
      onAction: onRetry,
      iconColor: AppColors.danger,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: iconSize ?? 64,
              color: iconColor ?? AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 24),
              AppButton(
                text: actionText!,
                onPressed: onAction,
                variant: ButtonVariant.outline,
                isExpanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
