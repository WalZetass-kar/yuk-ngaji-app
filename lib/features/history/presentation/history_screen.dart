import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/widgets/app_card.dart';
import 'package:yuk_ngaji/core/widgets/status_badge.dart';
import 'package:yuk_ngaji/core/widgets/empty_state.dart';
import 'package:yuk_ngaji/features/history/providers/history_provider.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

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
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);
    final currentFilter = ref.watch(historyFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Text(
                'Riwayat Mengaji',
                style: TextStyle(fontFamily: 'Poppins', 
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: ['Semua', 'Selesai', 'Belum Selesai'].map((filter) {
                  final isSelected = currentFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        ref.read(historyFilterProvider.notifier).state = filter;
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        child: Text(
                          filter,
                          style: TextStyle(fontFamily: 'Poppins', 
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: historyAsync.when(
                data: (history) {
                  final filtered = history.where((h) {
                    if (currentFilter == 'Semua') return true;
                    if (currentFilter == 'Selesai') return h.status == 'selesai';
                    return h.status != 'selesai';
                  }).toList();

                  if (filtered.isEmpty) {
                    return const EmptyState(
                      icon: Icons.history_outlined,
                      title: 'Belum ada riwayat',
                      message: 'Riwayat mengaji akan muncul di sini',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final isComplete = item.status == 'selesai';

                      return AppCard(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isComplete
                                    ? AppColors.successLight
                                    : AppColors.warningLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  '${item.juzNumber}',
                                  style: TextStyle(fontFamily: 'Poppins', 
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isComplete ? AppColors.success : AppColors.warning,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Minggu ${item.weekNumber}',
                                        style: TextStyle(fontFamily: 'Poppins', 
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '•',
                                        style: TextStyle(fontFamily: 'Poppins', 
                                          color: AppColors.textHint,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Juz ${item.juzNumber}',
                                        style: TextStyle(fontFamily: 'Poppins', 
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.startDate != null ? DateFormat('dd MMM yyyy').format(item.startDate!) : '-',
                                    style: TextStyle(fontFamily: 'Poppins', 
                                      fontSize: 12,
                                      color: AppColors.textHint,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge(
                              label: _getStatusLabel(item.status),
                              type: _getStatusType(item.status),
                              compact: true,
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const EmptyState(
                  icon: Icons.error_outline,
                  title: 'Gagal memuat riwayat',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
