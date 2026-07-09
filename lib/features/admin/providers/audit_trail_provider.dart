import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuditTrailItem {
  final String id;
  final String action;
  final String description;
  final DateTime timestamp;
  final String adminName;

  AuditTrailItem({
    required this.id,
    required this.action,
    required this.description,
    required this.timestamp,
    required this.adminName,
  });
}

class AuditTrailNotifier extends StateNotifier<AsyncValue<List<AuditTrailItem>>> {
  AuditTrailNotifier() : super(const AsyncValue.loading()) {
    fetchLogs();
  }

  Future<void> fetchLogs() async {
    state = const AsyncValue.loading();
    try {
      await Future.delayed(const Duration(seconds: 1));
      
      final data = [
        AuditTrailItem(
          id: '1',
          action: 'Verifikasi Setoran',
          description: 'Admin menyetujui setoran juz 30 dari Ahmad Syafii',
          timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
          adminName: 'Admin Utama',
        ),
        AuditTrailItem(
          id: '2',
          action: 'Tolak Setoran',
          description: 'Admin menolak setoran juz 1 dari Budi Santoso. Alasan: Gambar buram',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          adminName: 'Admin Utama',
        ),
        AuditTrailItem(
          id: '3',
          action: 'Ubah Status',
          description: 'Admin mengubah status periode menjadi Aktif',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          adminName: 'Super Admin',
        ),
        AuditTrailItem(
          id: '4',
          action: 'Tambah Anggota',
          description: 'Admin mendaftarkan anggota baru Siti Aminah',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          adminName: 'Admin Utama',
        ),
      ];
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final auditTrailProvider = StateNotifierProvider<AuditTrailNotifier, AsyncValue<List<AuditTrailItem>>>((ref) {
  return AuditTrailNotifier();
});
