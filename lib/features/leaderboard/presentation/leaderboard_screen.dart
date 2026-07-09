import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/services/supabase_service.dart';
import 'package:flutter_animate/flutter_animate.dart';

final activePeriodProvider = FutureProvider<String?>((ref) async {
  final supabase = ref.watch(supabaseServiceProvider);
  final periods = await supabase.getPeriods(status: 'active', limit: 1);
  if (periods.isNotEmpty) {
    return periods.first['id'] as String;
  }
  return null;
});

final leaderboardProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, periodId) async {
  final supabase = ref.watch(supabaseServiceProvider);
  return await supabase.getLeaderboard(periodId, limit: 50);
});

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activePeriodAsync = ref.watch(activePeriodProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        elevation: 0,
      ),
      body: activePeriodAsync.when(
        data: (periodId) {
          if (periodId == null) {
            return _buildEmptyState('Tidak ada periode aktif saat ini.');
          }
          return _LeaderboardList(periodId: periodId);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _buildEmptyState('Terjadi kesalahan memuat periode: $error'),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events_outlined, size: 80, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardList extends ConsumerWidget {
  final String periodId;
  const _LeaderboardList({required this.periodId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider(periodId));

    return leaderboardAsync.when(
      data: (data) {
        if (data.isEmpty) {
          return const Center(child: Text('Belum ada data progres membaca.'));
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeaderTop3(data.take(3).toList()),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final actualIndex = index + 3;
                  if (actualIndex >= data.length) return null;
                  final user = data[actualIndex];
                  return _buildListTile(user, actualIndex + 1);
                },
                childCount: data.length > 3 ? data.length - 3 : 0,
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Text('Terjadi kesalahan memuat leaderboard: $error', style: const TextStyle(color: AppColors.danger)),
      ),
    );
  }

  Widget _buildHeaderTop3(List<Map<String, dynamic>> top3) {
    if (top3.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16.0),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (top3.length > 1) _buildTopPodium(top3[1], 2, Colors.grey.shade400, 100),
          _buildTopPodium(top3[0], 1, Colors.amber.shade400, 140),
          if (top3.length > 2) _buildTopPodium(top3[2], 3, Colors.brown.shade400, 90),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.2, end: 0, curve: Curves.easeOut);
  }

  Widget _buildTopPodium(Map<String, dynamic> user, int rank, Color medalColor, double height) {
    final name = user['full_name'] ?? 'Hamba Allah';
    final juzCount = user['total_juz'] ?? 0;
    
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            CircleAvatar(
              radius: rank == 1 ? 40 : 32,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: rank == 1 ? 36 : 28,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  name.toString().substring(0, 1).toUpperCase(),
                  style: TextStyle(
                    fontSize: rank == 1 ? 24 : 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: medalColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                '$rank',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 80,
          child: Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Text(
          '$juzCount Juz',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 60,
          height: height,
          decoration: BoxDecoration(
            color: medalColor.withOpacity(0.8),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, -2),
              )
            ],
          ),
          child: Center(
            child: Text(
              '$rank',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white54,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListTile(Map<String, dynamic> user, int rank) {
    final name = user['full_name'] ?? 'Hamba Allah';
    final juzCount = user['total_juz'] ?? 0;
    final prodi = user['prodi'] ?? '-';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 30,
                child: Text(
                  '#$rank',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: AppColors.surfaceVariant,
                child: Text(
                  name.toString().substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          title: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            prodi,
            style: const TextStyle(fontSize: 12),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$juzCount Juz',
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ).animate().fadeIn(delay: (50 * rank).ms).slideX(begin: 0.1, end: 0),
    );
  }
}
