import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/features/super_admin/providers/super_admin_provider.dart';
import 'package:yuk_ngaji/features/super_admin/presentation/period_form_screen.dart';
import 'package:intl/intl.dart';
import 'package:yuk_ngaji/core/widgets/app_shimmer.dart';
import 'package:flutter_animate/flutter_animate.dart';

class PeriodsScreen extends ConsumerStatefulWidget {
  const PeriodsScreen({super.key});

  @override
  ConsumerState<PeriodsScreen> createState() => _PeriodsScreenState();
}

class _PeriodsScreenState extends ConsumerState<PeriodsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(superAdminProvider.notifier).loadPeriods());
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(superAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Kelola Periode',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: adminState.isLoading
          ? _buildSkeletonLoader()
          : adminState.periods.isEmpty
              ? _buildEmptyState()
              : _buildPeriodList(adminState.periods),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PeriodFormScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.textOnPrimary),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today, size: 64, color: AppColors.textHint),
          SizedBox(height: 16),
          Text(
            'Belum ada periode',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodList(List<Period> periods) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: periods.length,
      itemBuilder: (context, index) {
        final period = periods[index];
        return _buildPeriodCard(period).animate().fadeIn(delay: (index * 50).ms).slideX();
      },
    );
  }

  Future<void> _confirmDeletePeriod(Period period) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Periode', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold)),
        content: Text('Apakah Anda yakin ingin menghapus periode "${period.name}"?', style: const TextStyle(fontFamily: 'Poppins')),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Hapus', style: TextStyle(fontFamily: 'Poppins', color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await ref.read(superAdminProvider.notifier).deletePeriod(period.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Periode berhasil dihapus'), backgroundColor: AppColors.success),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus periode: $e'), backgroundColor: AppColors.danger),
          );
        }
      }
    }
  }

  Widget _buildPeriodCard(Period period) {
    final dateFormat = DateFormat('dd MMM yyyy');
    Color statusColor;
    Color statusBg;

    switch (period.status) {
      case 'active':
        statusColor = AppColors.success;
        statusBg = AppColors.successLight;
        break;
      case 'completed':
        statusColor = AppColors.info;
        statusBg = AppColors.infoLight;
        break;
      case 'upcoming':
        statusColor = AppColors.warning;
        statusBg = AppColors.warningLight;
        break;
      default:
        statusColor = AppColors.textSecondary;
        statusBg = AppColors.surface;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PeriodFormScreen(period: period),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    period.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    period.status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _confirmDeletePeriod(period),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(
                  '${dateFormat.format(period.startDate)} - ${dateFormat.format(period.endDate)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  period.status == 'Aktif'
                      ? Icons.check_circle
                      : Icons.arrow_forward_ios,
                  size: 14,
                  color: AppColors.textHint,
                ),
                const SizedBox(width: 8),
                Text(
                  period.status == 'Aktif'
                      ? 'Periode sedang berlangsung'
                      : period.status == 'Selesai'
                          ? 'Periode telah selesai'
                          : 'Periode akan datang',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppShimmer.rectangular(width: 120, height: 20, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
                  AppShimmer.rectangular(width: 60, height: 24, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                ],
              ),
              const SizedBox(height: 12),
              AppShimmer.rectangular(width: double.infinity, height: 16, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 8),
              AppShimmer.rectangular(width: 150, height: 16, shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
            ],
          ),
        );
      },
    );
  }
}
