import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/widgets/empty_state.dart';
import 'package:yuk_ngaji/features/history/providers/activity_log_provider.dart';
import 'package:intl/intl.dart';

class ActivityLogScreen extends ConsumerWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(activityLogsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Riwayat Aktivitas',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: logsAsync.when(
        data: (logs) {
          if (logs.isEmpty) {
            return const EmptyState(
              icon: Icons.history,
              title: 'Belum ada aktivitas',
              message: 'Riwayat aktivitas admin akan muncul di sini',
            );
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Waktu', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Admin', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Aksi', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Deskripsi', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold))),
                ],
                rows: logs.map((log) {
                  return DataRow(
                    cells: [
                      DataCell(Text(DateFormat('dd MMM yyyy, HH:mm').format(log.createdAt), style: const TextStyle(fontFamily: 'Poppins'))),
                      DataCell(Text(log.adminName, style: const TextStyle(fontFamily: 'Poppins'))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            log.action,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      DataCell(Text(log.description, style: const TextStyle(fontFamily: 'Poppins'))),
                    ],
                  );
                }).toList(),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (_, __) => const EmptyState(
          icon: Icons.error_outline,
          title: 'Gagal memuat riwayat aktivitas',
        ),
      ),
    );
  }
}
