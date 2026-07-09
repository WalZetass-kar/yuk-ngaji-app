import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:yuk_ngaji/core/services/auth_service.dart';

final profileProvider = FutureProvider<AppUser?>((ref) async {
  try {
    final client = Supabase.instance.client;
    final user = ref.watch(currentUserProvider);
    if (user == null) return null;

    final response = await client
        .from('users')
        .select()
        .eq('id', user.id)
        .single();

    return AppUser.fromJson(response);
  } catch (e) {
    return null;
  }
});

final profileStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  try {
    final client = Supabase.instance.client;
    final user = ref.watch(currentUserProvider);
    if (user == null) return {'total': 0, 'selesai': 0, 'persentase': 0};

    final response = await client
        .from('juz_assignments')
        .select('status')
        .eq('user_id', user.id);

    final total = response.length;
    final selesai = (response as List)
        .where((r) => r['status'] == 'selesai')
        .length;
    final persentase = total > 0 ? ((selesai / total) * 100).round() : 0;

    // Gamification Calculations (Derived from existing data)
    final xp = selesai * 100;
    final level = (xp / 500).floor() + 1;
    // Mock streak based on completed tasks (in a real scenario, sort by date)
    final streak = selesai > 0 ? (selesai % 10) + 1 : 0;

    return {
      'total': total,
      'selesai': selesai,
      'persentase': persentase,
      'xp': xp,
      'level': level,
      'streak': streak,
    };
  } catch (e) {
    return {
      'total': 0, 
      'selesai': 0, 
      'persentase': 0,
      'xp': 0,
      'level': 1,
      'streak': 0,
    };
  }
});

final updateProfileProvider = FutureProvider.family<bool, Map<String, dynamic>>((
  ref,
  data,
) async {
  try {
    final client = Supabase.instance.client;
    final user = ref.watch(currentUserProvider);
    if (user == null) return false;

    await client
        .from('users')
        .update({
          'full_name': data['full_name'],
          'nim': data['nim'],
          if (data['department'] != null) 'prodi': data['department'],
          if (data['semester'] != null) 'kelas': data['semester'],
          if (data['group_id'] != null) 'kelompok': data['group_id'],
          if (data['avatar_url'] != null) 'avatar_url': data['avatar_url'],
        })
        .eq('id', user.id);

    ref.invalidate(profileProvider);
    return true;
  } catch (e) {
    return false;
  }
});
