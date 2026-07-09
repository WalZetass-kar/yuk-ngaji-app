import 'package:flutter_riverpod/flutter_riverpod.dart';

class VerificationItem {
  final String id;
  final String memberName;
  final String juz;
  final String proofImageUrl;
  final DateTime submittedAt;

  VerificationItem({
    required this.id,
    required this.memberName,
    required this.juz,
    required this.proofImageUrl,
    required this.submittedAt,
  });
}

class VerificationNotifier extends StateNotifier<AsyncValue<List<VerificationItem>>> {
  VerificationNotifier() : super(const AsyncValue.loading()) {
    fetchQueue();
  }

  Future<void> fetchQueue() async {
    state = const AsyncValue.loading();
    try {
      final client = Supabase.instance.client;
      // Note: Assumes a join with users and tasks tables or just using juz_assignments.
      // We will pull from juz_assignments where status is Menunggu Verifikasi
      final response = await client.from('juz_assignments').select('''
        id,
        juz_number,
        status,
        proof_image_url,
        updated_at,
        users!inner(full_name)
      ''').eq('status', 'Menunggu Verifikasi');
      
      final data = (response as List).map((json) {
        return VerificationItem(
          id: json['id'].toString(), // id in juz_assignments
          memberName: json['users']['full_name'] as String? ?? 'Tanpa Nama',
          juz: 'Juz ${json['juz_number']}',
          proofImageUrl: json['proof_image_url'] as String? ?? '', 
          submittedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : DateTime.now(),
        );
      }).toList();

      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> approve(String id) async {
    try {
      final client = Supabase.instance.client;
      await client.from('juz_assignments').update({
        'status': 'Selesai',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);
      
      if (state.hasValue) {
        state = AsyncValue.data(
          state.value!.where((item) => item.id != id).toList(),
        );
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> reject(String id, String reason) async {
    try {
      final client = Supabase.instance.client;
      await client.from('juz_assignments').update({
        'status': 'Ditolak',
        'rejection_reason': reason, // Make sure rejection_reason column exists or ignore this field
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);

      if (state.hasValue) {
        state = AsyncValue.data(
          state.value!.where((item) => item.id != id).toList(),
        );
      }
    } catch (e) {
      // Handle error
    }
  }
}

final verificationQueueProvider = StateNotifierProvider<VerificationNotifier, AsyncValue<List<VerificationItem>>>((ref) {
  return VerificationNotifier();
});
