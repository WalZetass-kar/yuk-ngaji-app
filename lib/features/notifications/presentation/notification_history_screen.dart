import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/widgets/app_card.dart';
import 'package:yuk_ngaji/core/widgets/empty_state.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:yuk_ngaji/features/notifications/providers/notification_provider.dart';
import 'package:intl/intl.dart';

class NotificationHistoryScreen extends ConsumerWidget {
  const NotificationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Riwayat Notifikasi',
          style: TextStyle(fontFamily: 'Poppins', 
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_outlined,
              title: 'Belum ada notifikasi',
              message: 'Notifikasi akan muncul di sini',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final item = notifications[index];
              return _NotificationItemWidget(
                item: item,
                onTap: () {
                  if (!item.isRead) {
                    ref.read(markNotificationReadProvider(item.id).future);
                  }
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const EmptyState(
          icon: Icons.error_outline,
          title: 'Gagal memuat notifikasi',
        ),
      ),
    );
  }
}

class _NotificationItemWidget extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback? onTap;

  const _NotificationItemWidget({
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    IconData getIcon() {
      if (item.type == 'juz_completed' || item.title.toLowerCase().contains('selesai')) {
        return Icons.verified;
      }
      if (item.type == 'proof_uploaded' || item.title.toLowerCase().contains('bukti')) {
        return Icons.upload_file;
      }
      if (item.type == 'announcement' || item.title.toLowerCase().contains('pengumuman')) {
        return Icons.campaign;
      }
      if (item.type == 'reminder' || item.title.toLowerCase().contains('pengingat')) {
        return Icons.alarm;
      }
      return item.isRead
          ? Icons.notifications_none_outlined
          : Icons.notifications_active_outlined;
    }

    Color getIconColor() {
      if (item.type == 'juz_completed' || item.title.toLowerCase().contains('selesai')) {
        return Colors.green;
      }
      if (item.type == 'proof_uploaded' || item.title.toLowerCase().contains('bukti')) {
        return Colors.blue;
      }
      if (item.type == 'announcement' || item.title.toLowerCase().contains('pengumuman')) {
        return Colors.orange;
      }
      if (item.type == 'reminder' || item.title.toLowerCase().contains('pengingat')) {
        return Colors.red;
      }
      return item.isRead ? AppColors.textHint : AppColors.primary;
    }

    return AppCard(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      onTap: onTap,
      backgroundColor: item.isRead ? AppColors.background : AppColors.surfaceVariant,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.isRead
                  ? AppColors.surface
                  : getIconColor().withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              getIcon(),
              color: item.isRead ? AppColors.textHint : getIconColor(),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(fontFamily: 'Poppins', 
                    fontSize: 14,
                    fontWeight: item.isRead ? FontWeight.normal : FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.body,
                  style: TextStyle(fontFamily: 'Poppins', 
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  _formatTime(item.createdAt),
                  style: TextStyle(fontFamily: 'Poppins', 
                    fontSize: 11,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          if (!item.isRead)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: getIconColor(),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit yang lalu';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} jam yang lalu';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} hari yang lalu';
    } else {
      return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
    }
  }
}
