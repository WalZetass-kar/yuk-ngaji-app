import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

class MonitoringItem {
  final String assignmentId;
  final String userId;
  final String name;
  final String kelompok;
  final int juzNumber;
  final String status;
  final String? proofUrl;
  final DateTime? completedAt;
  final String? adminNote;

  MonitoringItem({
    required this.assignmentId,
    required this.userId,
    required this.name,
    required this.kelompok,
    required this.juzNumber,
    required this.status,
    this.proofUrl,
    this.completedAt,
    this.adminNote,
  });
}

enum MonitoringFilter {
  semua,
  sudahSetor, // selesai
  belumSetor, // belum_siap, siap_mengaji
  pending,    // pending, menunggu_verifikasi
  disetujui,  // disetujui (maybe same as selesai)
  ditolak,    // ditolak
}

final monitoringFilterProvider = StateProvider<MonitoringFilter>((ref) => MonitoringFilter.semua);
final monitoringSearchProvider = StateProvider<String>((ref) => '');

final monitoringListProvider = FutureProvider<List<MonitoringItem>>((ref) async {
  try {
    final client = Supabase.instance.client;
    // Get all users and their CURRENT juz assignment (maybe the active period one). 
    // Wait, let's query juz_assignments and join users to get name and kelompok.
    final response = await client
        .from('juz_assignments')
        .select('id, user_id, juz_number, status, proof_url, completed_at, admin_note, users(name, kelompok)')
        .order('completed_at', ascending: false);

    List<MonitoringItem> items = [];
    for (final item in response as List) {
      final user = item['users'];
      if (user == null) continue; // Skip if no user data
      
      items.add(MonitoringItem(
        assignmentId: item['id'],
        userId: item['user_id'],
        name: user['name'] ?? 'Tanpa Nama',
        kelompok: user['kelompok'] ?? '-',
        juzNumber: item['juz_number'],
        status: item['status'] ?? 'belum_siap',
        proofUrl: item['proof_url'],
        completedAt: item['completed_at'] != null ? DateTime.parse(item['completed_at']) : null,
        adminNote: item['admin_note'],
      ));
    }
    
    return items;
  } catch (e) {
    _logger.e('Error fetching monitoring data: $e');
    return [];
  }
});

final filteredMonitoringListProvider = Provider<List<MonitoringItem>>((ref) {
  final list = ref.watch(monitoringListProvider).value ?? [];
  final filter = ref.watch(monitoringFilterProvider);
  final search = ref.watch(monitoringSearchProvider).toLowerCase();

  return list.where((item) {
    // Apply search
    if (search.isNotEmpty && !item.name.toLowerCase().contains(search) && !item.kelompok.toLowerCase().contains(search)) {
      return false;
    }
    
    // Apply filter
    switch (filter) {
      case MonitoringFilter.semua:
        return true;
      case MonitoringFilter.sudahSetor:
        return item.status == 'selesai' || item.status == 'disetujui';
      case MonitoringFilter.belumSetor:
        return item.status == 'belum_siap' || item.status == 'siap_mengaji';
      case MonitoringFilter.pending:
        return item.status == 'pending' || item.status == 'menunggu_verifikasi';
      case MonitoringFilter.disetujui:
        return item.status == 'disetujui';
      case MonitoringFilter.ditolak:
        return item.status == 'ditolak';
    }
  }).toList();
});

final monitoringActionProvider = Provider((ref) => MonitoringActionService(ref));

class MonitoringActionService {
  final Ref ref;
  MonitoringActionService(this.ref);

  Future<bool> updateStatus(String assignmentId, String status, {String? adminNote}) async {
    try {
      final client = Supabase.instance.client;
      await client.from('juz_assignments').update({
        'status': status,
        if (adminNote != null) 'admin_note': adminNote,
      }).eq('id', assignmentId);
      
      ref.invalidate(monitoringListProvider);
      return true;
    } catch (e) {
      _logger.e('Error updating status: $e');
      return false;
    }
  }
}
