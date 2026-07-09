import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/widgets/app_card.dart';
import 'package:yuk_ngaji/core/widgets/empty_state.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:yuk_ngaji/features/announcements/providers/announcements_provider.dart';
import 'package:intl/intl.dart';
import 'package:yuk_ngaji/core/widgets/app_shimmer.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnnouncementsScreen extends ConsumerWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Text(
                'Pengumuman',
                style: TextStyle(fontFamily: 'Poppins', 
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: announcementsAsync.when(
                data: (announcements) {
                  if (announcements.isEmpty) {
                    return const EmptyState(
                      icon: Icons.campaign_outlined,
                      title: 'Belum ada pengumuman',
                      message: 'Pengumuman akan muncul di sini',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: announcements.length,
                    itemBuilder: (context, index) {
                      final item = announcements[index];
                      return _AnnouncementCard(item: item).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1, end: 0);
                    },
                  );
                },
                loading: () => ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: 4,
                  itemBuilder: (context, index) => AppShimmer.rectangular(
                    width: double.infinity,
                    height: 80,
                    margin: const EdgeInsets.only(bottom: 12),
                    shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                error: (_, __) => const EmptyState(
                  icon: Icons.error_outline,
                  title: 'Gagal memuat pengumuman',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnnouncementCard extends StatefulWidget {
  final Announcement item;

  const _AnnouncementCard({required this.item});

  @override
  State<_AnnouncementCard> createState() => _AnnouncementCardState();
}

class _AnnouncementCardState extends State<_AnnouncementCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.warning,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.title,
                      style: TextStyle(fontFamily: 'Poppins', 
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd MMMM yyyy • HH:mm').format(widget.item.createdAt),
                      style: TextStyle(fontFamily: 'Poppins', 
                        fontSize: 11,
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                _isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: AppColors.textHint,
              ),
            ],
          ),
          if (_isExpanded) ...[
            const SizedBox(height: 12),
            const Divider(color: AppColors.divider),
            const SizedBox(height: 12),
            Text(
              widget.item.content,
              style: TextStyle(fontFamily: 'Poppins', 
                fontSize: 14,
                color: AppColors.textPrimary,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
