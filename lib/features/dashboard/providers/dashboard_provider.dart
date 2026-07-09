import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:yuk_ngaji/core/services/auth_service.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

final currentPeriodeProvider = FutureProvider<Periode?>((ref) async {
  try {
    final client = Supabase.instance.client;
    final response = await client
        .from('periods')
        .select()
        .eq('status', 'active')
        .single();
    return Periode.fromJson(response);
  } catch (e) {
    _logger.e('Error fetching current periode: $e');
    return null;
  }
});

final currentWeekProvider = FutureProvider<WeekAssignment?>((ref) async {
  try {
    final client = Supabase.instance.client;
    final user = ref.watch(currentUserProvider);
    if (user == null) return null;

    final response = await client
        .from('juz_assignments')
        .select()
        .eq('user_id', user.id)
        .order('juz_number', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) return null;
    return WeekAssignment.fromJson(response);
  } catch (e) {
    _logger.e('Error fetching current week: $e');
    return null;
  }
});

final userAssignmentsProvider = FutureProvider<List<WeekAssignment>>((ref) async {
  try {
    final client = Supabase.instance.client;
    final user = ref.watch(currentUserProvider);
    if (user == null) return [];

    final response = await client
        .from('juz_assignments')
        .select()
        .eq('user_id', user.id)
        .order('juz_number', ascending: false);

    return (response as List)
        .map((json) => WeekAssignment.fromJson(json))
        .toList();
  } catch (e) {
    _logger.e('Error fetching assignments: $e');
    return [];
  }
});

final adminStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  try {
    final client = Supabase.instance.client;

    final totalResponse = await client.from('users').select('id').eq('role', 'user');
    
    // Status in assignments could be 'belum_siap', 'siap_mengaji', 'selesai', 'pending'
    final assignments = await client.from('juz_assignments').select('status');
    
    int siapMengaji = 0;
    int selesai = 0;
    int belumSiap = 0;
    int pending = 0;
    
    for (final item in assignments as List) {
      final status = item['status'] as String?;
      if (status == 'selesai' || status == 'disetujui') selesai++;
      else if (status == 'siap_mengaji') siapMengaji++;
      else if (status == 'belum_siap') belumSiap++;
      else if (status == 'pending' || status == 'menunggu_verifikasi') pending++;
    }

    final todayStart = DateTime.now().toUtc().copyWith(hour: 0, minute: 0, second: 0, millisecond: 0).toIso8601String();
    
    final todayUploadsResponse = await client
        .from('juz_assignments')
        .select('id')
        .inFilter('status', ['selesai', 'disetujui'])
        .gte('completed_at', todayStart);

    return {
      'total': totalResponse.length,
      'selesai': selesai,
      'belum_selesai': siapMengaji + belumSiap,
      'pending': pending,
      'today_uploads': todayUploadsResponse.length,
      'siap_mengaji': siapMengaji,
      'belum_siap': belumSiap,
    };
  } catch (e) {
    _logger.e('Error fetching admin stats: $e');
    return {
      'total': 0,
      'selesai': 0,
      'belum_selesai': 0,
      'pending': 0,
      'today_uploads': 0,
      'siap_mengaji': 0,
      'belum_siap': 0,
    };
  }
});

final adminMemberListProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  try {
    final client = Supabase.instance.client;

    final response = await client
        .from('users')
        .select('*, juz_assignments(*)')
        .eq('role', 'user')
        .order('name');

    return (response as List).map((e) => e as Map<String, dynamic>).toList();
  } catch (e) {
    _logger.e('Error fetching admin members: $e');
    return [];
  }
});

final announcementsProvider = FutureProvider<List<Announcement>>((ref) async {
  final client = Supabase.instance.client;
  final response = await client
      .from('announcements')
      .select()
      .order('created_at', ascending: false)
      .limit(10);
  return response.map((json) => Announcement.fromJson(json)).toList();
});

final latestAnnouncementProvider = Provider<Announcement?>((ref) {
  final announcements = ref.watch(announcementsProvider);
  return announcements.when(
    data: (list) => list.isNotEmpty ? list.first : null,
    loading: () => null,
    error: (_, __) => null,
  );
});

final weeklyChartDataProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  try {
    final client = Supabase.instance.client;
    final last7Days = DateTime.now().subtract(const Duration(days: 6)).toUtc().copyWith(hour: 0, minute: 0, second: 0, millisecond: 0);
    
    final response = await client
        .from('juz_assignments')
        .select('completed_at')
        .inFilter('status', ['selesai', 'disetujui'])
        .gte('completed_at', last7Days.toIso8601String())
        .order('completed_at');
        
    final Map<String, int> dailyData = {};
    for (int i=6; i>=0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      dailyData['${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'] = 0;
    }
    
    for (final item in response as List) {
      if (item['completed_at'] != null) {
         final date = DateTime.parse(item['completed_at']).toLocal();
         final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
         if (dailyData.containsKey(dateStr)) {
           dailyData[dateStr] = dailyData[dateStr]! + 1;
         }
      }
    }
    
    return dailyData.entries.map((e) => {'date': e.key, 'count': e.value}).toList();
  } catch (e) {
    _logger.e('Error fetching weekly chart data: $e');
    return [];
  }
});

final recentActivitiesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  try {
    final client = Supabase.instance.client;
    final response = await client
        .from('juz_assignments')
        .select('*, users(name)')
        .inFilter('status', ['selesai', 'disetujui'])
        .order('completed_at', ascending: false)
        .limit(5);
        
    return (response as List).map((e) => e as Map<String, dynamic>).toList();
  } catch (e) {
    _logger.e('Error fetching recent activities: $e');
    return [];
  }
});
