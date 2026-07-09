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
import 'package:yuk_ngaji/core/services/auth_service.dart';

class SuperAdminDashboard extends ConsumerStatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  ConsumerState<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends ConsumerState<SuperAdminDashboard> {
  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(adminStatsProvider);
    final weeklyDataAsync = ref.watch(weeklyChartDataProvider);
    final currentPeriodeAsync = ref.watch(currentPeriodeProvider);
    final recentActivitiesAsync = ref.watch(recentActivitiesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(adminStatsProvider);
            ref.invalidate(weeklyChartDataProvider);
            ref.invalidate(currentPeriodeProvider);
            ref.invalidate(recentActivitiesProvider);
          },
          child: CustomScrollView(
            slivers: [
              _buildHeader().animate().fade(duration: 400.ms).slideY(begin: 0.1, end: 0),
              _buildHeroSection(currentPeriodeAsync, statsAsync).animate().fade(duration: 400.ms, delay: 100.ms).slideY(begin: 0.1, end: 0),
              _buildQuickActions(context).animate().fade(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1, end: 0),
              _buildQuickStats(statsAsync).animate().fade(duration: 400.ms, delay: 300.ms).slideY(begin: 0.1, end: 0),
              _buildChartSection(statsAsync, weeklyDataAsync).animate().fade(duration: 400.ms, delay: 400.ms).slideY(begin: 0.1, end: 0),
              _buildRecentActivities(recentActivitiesAsync).animate().fade(duration: 400.ms, delay: 500.ms).slideY(begin: 0.1, end: 0),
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
                  'Super Admin',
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
                  icon: Icons.person_add_outlined,
                  label: 'Tambah\nAnggota',
                  color: AppColors.primary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MemberFormScreen())),
                ),
                _QuickActionItem(
                  icon: Icons.date_range_outlined,
                  label: 'Tambah\nPeriode',
                  color: AppColors.info,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PeriodFormScreen())),
                ),
                _QuickActionItem(
                  icon: Icons.menu_book_outlined,
                  label: 'Bagikan\nJuz',
                  color: AppColors.warning,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JuzAssignmentScreen())),
                ),
                _QuickActionItem(
                  icon: Icons.campaign_outlined,
                  label: 'Kirim\nPengumuman',
                  color: AppColors.success,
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
                      title: 'Anggota Aktif',
                      value: '${stats['total'] ?? 0}',
                      icon: Icons.people_outline,
                      color: AppColors.primary,
                    ),
                    _StatCard(
                      title: 'Juz Selesai',
                      value: '${stats['selesai'] ?? 0}',
                      icon: Icons.check_circle_outline,
                      color: AppColors.success,
                    ),
                    _StatCard(
                      title: 'Belum Selesai',
                      value: '${stats['belum_selesai'] ?? 0}',
                      icon: Icons.pending_actions_outlined,
                      color: AppColors.warning,
                    ),
                    _StatCard(
                      title: 'Menunggu Verifikasi',
                      value: '${stats['pending'] ?? 0}',
                      icon: Icons.hourglass_empty_outlined,
                      color: AppColors.info,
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

  Widget _buildChartSection(AsyncValue statsAsync, AsyncValue weeklyDataAsync) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              'Distribusi Status',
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
                child: statsAsync.when(
                  data: (stats) {
                    int selesai = stats['selesai'] ?? 0;
                    int siap = stats['siap_mengaji'] ?? 0;
                    int belumSiap = stats['belum_siap'] ?? 0;
                    
                    if (selesai == 0 && siap == 0 && belumSiap == 0) {
                      return const _EmptyState(icon: Icons.pie_chart_outline, title: 'Belum ada data', subtitle: 'Data distribusi belum tersedia.');
                    }
                    
                    return Row(
                      children: [
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 40,
                              sections: [
                                if (selesai > 0) PieChartSectionData(color: AppColors.success, value: selesai.toDouble(), title: '$selesai', radius: 40, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                                if (siap > 0) PieChartSectionData(color: AppColors.info, value: siap.toDouble(), title: '$siap', radius: 40, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                                if (belumSiap > 0) PieChartSectionData(color: AppColors.warning, value: belumSiap.toDouble(), title: '$belumSiap', radius: 40, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLegendItem(color: AppColors.success, text: 'Selesai'),
                            const SizedBox(height: 8),
                            _buildLegendItem(color: AppColors.info, text: 'Siap Mengaji'),
                            const SizedBox(height: 8),
                            _buildLegendItem(color: AppColors.warning, text: 'Belum Siap'),
                          ],
                        )
                      ],
                    );
                  },
                  loading: () => AppShimmer.rectangular(width: double.infinity, height: 220, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  error: (e, s) => const _EmptyState(icon: Icons.error_outline, title: 'Error', subtitle: 'Gagal memuat chart'),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              'Progress 7 Hari Terakhir',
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
                    if (data.isEmpty) return const _EmptyState(icon: Icons.show_chart, title: 'Belum ada data', subtitle: 'Data progress belum tersedia.');
                    
                    List<FlSpot> spots = [];
                    double maxY = 5;
                    for (int i=0; i<data.length; i++) {
                       double y = (data[i]['count'] as num).toDouble();
                       if (y > maxY) maxY = y;
                       spots.add(FlSpot(i.toDouble(), y));
                    }
                    
                    return LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true, drawVerticalLine: false),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                int idx = value.toInt();
                                if (idx >= 0 && idx < data.length) {
                                  final dateParts = data[idx]['date'].toString().split('-');
                                  if (dateParts.length == 3) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text('${dateParts[2]}/${dateParts[1]}', style: const TextStyle(fontFamily: 'Poppins', fontSize: 10, color: AppColors.textSecondary)),
                                    );
                                  }
                                }
                                return const SizedBox();
                              },
                              reservedSize: 30,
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
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: (data.length - 1).toDouble(),
                        minY: 0,
                        maxY: maxY + 2,
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: AppColors.primary,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(show: true, color: AppColors.primary.withValues(alpha: 0.2)),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => AppShimmer.rectangular(width: double.infinity, height: 220, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  error: (e, s) => const _EmptyState(icon: Icons.error_outline, title: 'Error', subtitle: 'Gagal memuat progress'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLegendItem({required Color color, required String text}) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 12, color: AppColors.textPrimary),
        ),
      ],
    );
  }
  
  Widget _buildRecentActivities(AsyncValue<List<Map<String, dynamic>>> recentActivitiesAsync) {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              'Aktivitas Terbaru',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          recentActivitiesAsync.when(
            data: (activities) {
              if (activities.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: AppCard(
                    padding: EdgeInsets.all(16),
                    child: _EmptyState(icon: Icons.history, title: 'Belum ada aktivitas', subtitle: 'Belum ada data aktivitas terbaru.'),
                  ),
                );
              }
              
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: activities.length,
                itemBuilder: (context, index) {
                  final item = activities[index];
                  final userName = item['users']?['name'] ?? 'Seseorang';
                  final juzNum = item['juz_number'];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check, color: AppColors.success, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$userName menyelesaikan Juz $juzNum',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Baru saja', // TODO: Format completed_at to real time ago
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: 3,
              itemBuilder: (_, __) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: AppShimmer.rectangular(width: double.infinity, height: 64, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ),
            error: (_, __) => const SizedBox.shrink(),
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
