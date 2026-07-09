import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/widgets/app_card.dart';
import 'package:yuk_ngaji/core/widgets/app_shimmer.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:yuk_ngaji/features/dashboard/providers/dashboard_provider.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/juz_assignment_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/member_form_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/period_form_screen.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/announcement_form_screen.dart';
import 'package:yuk_ngaji/features/admin/presentation/verification_queue_screen.dart';
import 'package:yuk_ngaji/features/admin/presentation/audit_trail_screen.dart';
import 'package:yuk_ngaji/core/services/auth_service.dart';

class AdminDashboard extends ConsumerStatefulWidget {
  const AdminDashboard({super.key});

  @override
  ConsumerState<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends ConsumerState<AdminDashboard> {
  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(adminStatsProvider);
    final weeklyDataAsync = ref.watch(weeklyChartDataProvider);
    final currentPeriodeAsync = ref.watch(currentPeriodeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(adminStatsProvider);
            ref.invalidate(weeklyChartDataProvider);
            ref.invalidate(currentPeriodeProvider);
          },
          child: CustomScrollView(
            slivers: [
              _buildHeader().animate().fade(duration: 400.ms).slideY(begin: 0.1, end: 0),
              _buildHeroSection(currentPeriodeAsync, statsAsync).animate().fade(duration: 400.ms, delay: 100.ms).slideY(begin: 0.1, end: 0),
              _buildQuickActions(context).animate().fade(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1, end: 0),
              _buildQuickStats(statsAsync).animate().fade(duration: 400.ms, delay: 300.ms).slideY(begin: 0.1, end: 0),
              _buildChartSection(weeklyDataAsync).animate().fade(duration: 400.ms, delay: 400.ms).slideY(begin: 0.1, end: 0),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Admin',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            IconButton(
              onPressed: () => _showLogoutDialog(context),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.dangerLight.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.power_settings_new, color: AppColors.danger, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar Aplikasi', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        content: const Text('Apakah Anda yakin ingin keluar?', style: TextStyle(fontFamily: 'Poppins')),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(authServiceProvider).signOut();
              if (context.mounted) {
                context.go('/login');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Keluar', style: TextStyle(fontFamily: 'Poppins', color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(AsyncValue currentPeriodeAsync, AsyncValue statsAsync) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: currentPeriodeAsync.when(
          data: (periode) {
            if (periode == null) {
              return const AppCard(
                padding: EdgeInsets.all(20),
                backgroundColor: AppColors.primary,
                child: Center(
                  child: Text(
                    'Tidak ada periode aktif',
                    style: TextStyle(color: Colors.white, fontFamily: 'Poppins'),
                  ),
                ),
              );
            }

            final now = DateTime.now();
            final daysLeft = periode.endDate.difference(now).inDays;
            
            return AppCard(
              padding: const EdgeInsets.all(20),
              backgroundColor: AppColors.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          periode.name,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          daysLeft > 0 ? '$daysLeft hari lagi' : 'Berakhir',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  statsAsync.when(
                    data: (stats) {
                      final total = stats['total'] ?? 0;
                      final selesai = stats['selesai'] ?? 0;
                      final progress = total > 0 ? (selesai / total) : 0.0;
                      
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Progress Seluruh Anggota',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                              Text(
                                '${(progress * 100).toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.white.withValues(alpha: 0.2),
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            borderRadius: BorderRadius.circular(4),
                            minHeight: 8,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$selesai dari $total anggota selesai',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => AppShimmer.rectangular(width: double.infinity, height: 40, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            );
          },
          loading: () => AppShimmer.rectangular(width: double.infinity, height: 130, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              'Aksi Cepat',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          SizedBox(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _QuickActionItem(
                  icon: Icons.verified_user_outlined,
                  label: 'Verifikasi\nSetoran',
                  color: AppColors.primary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VerificationQueueScreen())),
                ),
                _QuickActionItem(
                  icon: Icons.history_outlined,
                  label: 'Log\nAktivitas',
                  color: AppColors.info,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuditTrailScreen())),
                ),
                _QuickActionItem(
                  icon: Icons.person_add_outlined,
                  label: 'Tambah\nAnggota',
                  color: AppColors.success,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MemberFormScreen())),
                ),
                _QuickActionItem(
                  icon: Icons.date_range_outlined,
                  label: 'Tambah\nPeriode',
                  color: AppColors.warning,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PeriodFormScreen())),
                ),
                _QuickActionItem(
                  icon: Icons.menu_book_outlined,
                  label: 'Bagikan\nJuz',
                  color: Colors.orange,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JuzAssignmentScreen())),
                ),
                _QuickActionItem(
                  icon: Icons.campaign_outlined,
                  label: 'Kirim\nPengumuman',
                  color: Colors.teal,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementFormScreen())),
                ),
                _QuickActionItem(
                  icon: Icons.bar_chart_outlined,
                  label: 'Lihat\nLaporan',
                  color: Colors.purple,
                  onTap: () => context.go('/laporan'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(AsyncValue statsAsync) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              'Statistik Kilat',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: statsAsync.when(
              data: (stats) {
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _StatCard(
                      title: 'Upload Hari Ini',
                      value: '${stats['today_uploads'] ?? 0}',
                      icon: Icons.upload_file_outlined,
                      color: AppColors.info,
                    ),
                    _StatCard(
                      title: 'Anggota Aktif',
                      value: '${stats['total'] ?? 0}',
                      icon: Icons.people_outline,
                      color: AppColors.primary,
                    ),
                    _StatCard(
                      title: 'Selesai',
                      value: '${stats['selesai'] ?? 0}',
                      icon: Icons.check_circle_outline,
                      color: AppColors.success,
                    ),
                    _StatCard(
                      title: 'Belum Mengaji',
                      value: '${stats['belum_selesai'] ?? 0}',
                      icon: Icons.pending_actions_outlined,
                      color: AppColors.warning,
                    ),
                  ],
                );
              },
              loading: () => GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: List.generate(4, (_) => AppShimmer.rectangular(width: double.infinity, height: double.infinity, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection(AsyncValue weeklyDataAsync) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              'Progress Mingguan',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AppCard(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 220,
                child: weeklyDataAsync.when(
                  data: (data) {
                    if (data.isEmpty) {
                      return const _EmptyState(
                        icon: Icons.bar_chart_outlined,
                        title: 'Belum ada data',
                        subtitle: 'Data grafik mingguan belum tersedia saat ini.',
                      );
                    }
                    return BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (data.map((e) => ((e['selesai'] as num?) ?? 0) + ((e['belum_selesai'] as num?) ?? 0)).fold(0.0, (a, b) => a > (b as double) ? a : b)).toDouble() + 5,
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              String label = rodIndex == 0 ? 'Selesai' : 'Belum Selesai';
                              return BarTooltipItem(
                                '$label\n${rod.toY.toInt()}',
                                const TextStyle(fontFamily: 'Poppins', color: Colors.white, fontWeight: FontWeight.bold),
                              );
                            }
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < data.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      'M${data[idx]['week']}',
                                      style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, color: AppColors.textSecondary),
                                    ),
                                  );
                                }
                                return const Text('');
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, color: AppColors.textSecondary),
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 10,
                          getDrawingHorizontalLine: (value) => const FlLine(
                            color: AppColors.divider,
                            strokeWidth: 1,
                            dashArray: [5, 5],
                          ),
                        ),
                        barGroups: data.asMap().entries.map((entry) {
                          final selesai = (entry.value['selesai'] as num?)?.toDouble() ?? 0;
                          final belumSelesai = (entry.value['belum_selesai'] as num?)?.toDouble() ?? 0;
                          return BarChartGroupData(
                            x: entry.key,
                            barRods: [
                              BarChartRodData(
                                toY: selesai,
                                color: AppColors.success,
                                width: 12,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                              ),
                              BarChartRodData(
                                toY: belumSelesai,
                                color: AppColors.warning,
                                width: 12,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    );
                  },
                  loading: () => AppShimmer.rectangular(width: double.infinity, height: 220, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  error: (_, __) => const _EmptyState(
                    icon: Icons.error_outline,
                    title: 'Gagal memuat',
                    subtitle: 'Terjadi kesalahan saat memuat grafik.',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  height: 1.2,
                ),
                maxLines: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
