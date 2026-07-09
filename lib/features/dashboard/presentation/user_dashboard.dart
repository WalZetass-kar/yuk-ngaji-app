import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/widgets/app_card.dart';
import 'package:yuk_ngaji/core/widgets/status_badge.dart';
import 'package:yuk_ngaji/core/services/auth_service.dart';
import 'package:yuk_ngaji/core/models/user_model.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:yuk_ngaji/core/widgets/app_shimmer.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:yuk_ngaji/features/dashboard/providers/dashboard_provider.dart';
import 'package:yuk_ngaji/features/notifications/providers/notification_provider.dart';
import 'package:yuk_ngaji/features/notifications/presentation/notification_history_screen.dart';
import 'package:yuk_ngaji/features/announcements/presentation/announcements_screen.dart';
import 'package:yuk_ngaji/features/profile/providers/profile_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class UserDashboard extends ConsumerStatefulWidget {
  const UserDashboard({super.key});

  @override
  ConsumerState<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends ConsumerState<UserDashboard> {
  late Timer _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateCountdown();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
  }

  void _updateCountdown() {
    final periode = ref.read(currentPeriodeProvider).valueOrNull;
    if (periode != null) {
      final now = DateTime.now();
      final end = periode.endDate;
      if (end.isAfter(now)) {
        setState(() {
          _remaining = end.difference(now);
        });
      } else {
        setState(() {
          _remaining = Duration.zero;
        });
      }
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatCountdownShort(Duration d) {
    if (d.inDays > 0) {
      return '${d.inDays} Hr ${d.inHours.remainder(24)} Jam';
    }
    return '${d.inHours.remainder(24)} Jam ${d.inMinutes.remainder(60)} Min';
  }

  StatusType _getStatusType(String status) {
    switch (status) {
      case 'selesai':
        return StatusType.success;
      case 'siap_mengaji':
        return StatusType.warning;
      case 'belum_siap':
        return StatusType.danger;
      default:
        return StatusType.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'selesai':
        return 'Selesai';
      case 'siap_mengaji':
        return 'Siap Mengaji';
      case 'belum_siap':
        return 'Belum Siap';
      default:
        return 'Belum Lapor';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final periodeAsync = ref.watch(currentPeriodeProvider);
    final weekAsync = ref.watch(currentWeekProvider);
    final announcement = ref.watch(latestAnnouncementProvider);
    final assignmentsAsync = ref.watch(userAssignmentsProvider);
    final statsAsync = ref.watch(profileStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(currentUserProvider);
          ref.invalidate(currentPeriodeProvider);
          ref.invalidate(currentWeekProvider);
          ref.invalidate(announcementsProvider);
          ref.invalidate(userAssignmentsProvider);
          ref.invalidate(unreadNotificationCountProvider);
          ref.invalidate(profileStatsProvider);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeroSection(user, periodeAsync).animate().fade(duration: 400.ms).slideY(begin: 0.1, end: 0),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverToBoxAdapter(
              child: _buildCurrentTaskCard(weekAsync, user).animate().fade(duration: 400.ms, delay: 100.ms).slideY(begin: 0.1, end: 0),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverToBoxAdapter(
              child: _buildGamificationSnippet(statsAsync).animate().fade(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1, end: 0),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverToBoxAdapter(
              child: _buildRecentAnnouncements(announcement).animate().fade(duration: 400.ms, delay: 300.ms).slideY(begin: 0.1, end: 0),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            SliverToBoxAdapter(
              child: _buildActivityHistory(assignmentsAsync).animate().fade(duration: 400.ms, delay: 400.ms).slideY(begin: 0.1, end: 0),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(UserModel? user, AsyncValue<Periode?> periodeAsync) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      backgroundImage: user?.avatarUrl != null ? CachedNetworkImageProvider(user!.avatarUrl!) : null,
                      child: user?.avatarUrl == null ? const Icon(Icons.person, color: Colors.white) : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Halo,", style: TextStyle(fontFamily: 'Poppins', color: Colors.white70, fontSize: 14)),
                          Text(
                            user?.fullName ?? "User",
                            style: const TextStyle(fontFamily: 'Poppins', color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Consumer(
                builder: (context, ref, child) {
                  final unreadCount = ref.watch(unreadNotificationCountProvider);
                  final showBadge = (unreadCount.value ?? 0) > 0;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                       GestureDetector(
                         onTap: () => context.push('/search'),
                         child: Container(
                           padding: const EdgeInsets.all(10),
                           decoration: const BoxDecoration(
                             color: Colors.white24,
                             shape: BoxShape.circle,
                           ),
                           child: const Icon(Icons.search, color: Colors.white, size: 24),
                         ),
                       ),
                       const SizedBox(width: 8),
                       GestureDetector(
                         onTap: () => context.push('/leaderboard'),
                         child: Container(
                           padding: const EdgeInsets.all(10),
                           decoration: const BoxDecoration(
                             color: Colors.white24,
                             shape: BoxShape.circle,
                           ),
                           child: const Icon(Icons.leaderboard, color: Colors.white, size: 24),
                         ),
                       ),
                       const SizedBox(width: 8),
                       GestureDetector(
                         onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationHistoryScreen())),
                         child: Stack(
                           clipBehavior: Clip.none,
                           children: [
                             Container(
                               padding: const EdgeInsets.all(10),
                               decoration: const BoxDecoration(
                                 color: Colors.white24,
                                 shape: BoxShape.circle,
                               ),
                               child: const Icon(Icons.notifications_none, color: Colors.white, size: 24),
                             ),
                             if (showBadge)
                               Positioned(
                                 right: -2,
                                 top: -2,
                                 child: Container(
                                   padding: const EdgeInsets.all(4),
                                   decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                                   child: Text(
                                     (unreadCount.value ?? 0) > 99 ? '99+' : '${unreadCount.value ?? 0}',
                                     style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                                   ),
                                 ),
                               ),
                           ],
                         ),
                       ),
                    ],
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          periodeAsync.when(
            data: (periode) {
              if (periode == null) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.calendar_today, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Periode Aktif", style: TextStyle(fontFamily: 'Poppins', color: Colors.white70, fontSize: 12)),
                          Text(periode.name, style: const TextStyle(fontFamily: 'Poppins', color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text("Sisa Waktu", style: TextStyle(fontFamily: 'Poppins', color: Colors.white70, fontSize: 12)),
                        Text(
                          _formatCountdownShort(_remaining),
                          style: const TextStyle(fontFamily: 'Poppins', color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
            loading: () => _buildSkeleton(height: 72, borderRadius: 16),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildGamificationSnippet(AsyncValue<Map<String, dynamic>> statsAsync) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.warningLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.local_fire_department, color: Colors.orange, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Streak", style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary, fontSize: 12)),
                        statsAsync.when(
                          data: (stats) => Text(
                            "${stats['streak'] ?? 0} Minggu",
                            style: const TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          loading: () => _buildSkeleton(height: 20, borderRadius: 4),
                          error: (_, __) => const Text("Error", style: TextStyle(fontSize: 14, color: AppColors.danger)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.infoLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.star_rounded, color: AppColors.info, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Poin", style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary, fontSize: 12)),
                        statsAsync.when(
                          data: (stats) => Text(
                            "${stats['xp'] ?? 0} XP",
                            style: const TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          loading: () => _buildSkeleton(height: 20, borderRadius: 4),
                          error: (_, __) => const Text("Error", style: TextStyle(fontSize: 14, color: AppColors.danger)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTaskCard(AsyncValue<WeekAssignment?> weekAsync, UserModel? user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Tugas Saat Ini",
            style: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          weekAsync.when(
            data: (week) {
              if (week == null) {
                return _buildEmptyState(
                  icon: Icons.task_alt,
                  title: "Belum Ada Tugas",
                  description: "Tugas mengaji kamu untuk minggu ini belum tersedia.",
                );
              }
              final progress = week.status == 'selesai' ? 1.0 : (week.status == 'siap_mengaji' ? 0.5 : 0.0);
              return AppCard(
                padding: const EdgeInsets.all(20),
                backgroundColor: AppColors.cardBackground,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "Kelompok ${user?.groupId ?? '-'}",
                            style: const TextStyle(fontFamily: 'Poppins', color: AppColors.primaryDark, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                        StatusBadge(
                          label: _getStatusLabel(week.status),
                          type: _getStatusType(week.status),
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(Icons.menu_book_rounded, color: Colors.white, size: 32),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Juz ${week.juzNumber}",
                                style: const TextStyle(fontFamily: 'Poppins', fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Minggu ke-${week.weekNumber}",
                                style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Progress", style: TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                        Text("${(progress * 100).toInt()}%", style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: AppColors.surfaceVariant,
                        valueColor: AlwaysStoppedAnimation<Color>(
                           week.status == 'selesai' ? AppColors.success : (week.status == 'siap_mengaji' ? AppColors.warning : AppColors.primary)
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                        ),
                        onPressed: () => context.push('/tugas/detail'),
                        child: const Text(
                          "Lihat / Upload Bukti",
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => _buildSkeleton(height: 260, borderRadius: 16),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentAnnouncements(Announcement? announcement) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Pengumuman Terbaru",
                style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementsScreen())),
                child: const Text(
                  "Lihat Semua",
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (announcement != null)
            AppCard(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementsScreen())),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.infoLight.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.campaign_rounded, color: AppColors.info),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          announcement.title,
                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          announcement.content,
                          style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            _buildEmptyState(
              icon: Icons.notifications_off_rounded,
              title: "Tidak ada pengumuman",
              description: "Belum ada pengumuman terbaru untuk saat ini.",
            ),
        ],
      ),
    );
  }

  Widget _buildActivityHistory(AsyncValue<List<WeekAssignment>> assignmentsAsync) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Riwayat Aktivitas",
            style: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          assignmentsAsync.when(
            data: (assignments) {
              if (assignments.isEmpty) {
                return _buildEmptyState(
                  icon: Icons.history_rounded,
                  title: "Belum Ada Riwayat",
                  description: "Kamu belum memiliki riwayat tugas mengaji.",
                );
              }
              final recent = assignments.take(3).toList();
              return Column(
                children: recent.map((assignment) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.bookmark_rounded, color: AppColors.primary, size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Juz ${assignment.juzNumber}",
                                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Minggu ke-${assignment.weekNumber}",
                                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: _getStatusLabel(assignment.status),
                            type: _getStatusType(assignment.status),
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => Column(
              children: [
                _buildSkeleton(height: 72, borderRadius: 12),
                const SizedBox(height: 12),
                _buildSkeleton(height: 72, borderRadius: 12),
              ],
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String title, required String description}) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: AppColors.textHint),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(description, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeleton({required double height, required double borderRadius}) {
    return AppShimmer.rectangular(
      width: double.infinity,
      height: height,
      shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
    );
  }
}
