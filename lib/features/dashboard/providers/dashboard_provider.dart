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

    final totalResponse = await client
        .from('users')
        .select('id')
        .eq('role', 'user');

    final readyResponse = await client
        .from('juz_assignments')
        .select('id')
        .eq('status', 'siap_mengaji');

    final doneResponse = await client
        .from('juz_assignments')
        .select('id')
        .eq('status', 'selesai');

    final notReadyResponse = await client
        .from('juz_assignments')
        .select('id')
        .eq('status', 'belum_siap');

    final adminResponse = await client
        .from('users')
        .select('id')
        .inFilter('role', ['admin', 'super_admin']);

    final todayStart = DateTime.now().toUtc().copyWith(hour: 0, minute: 0, second: 0, millisecond: 0).toIso8601String();
    
    final todayUploadsResponse = await client
        .from('juz_assignments')
        .select('id')
        .eq('status', 'selesai')
        .gte('completed_at', todayStart);

    return {
      'total': totalResponse.length,
      'admins': adminResponse.length,
      'siap_mengaji': readyResponse.length,
      'selesai': doneResponse.length,
      'belum_selesai': readyResponse.length + notReadyResponse.length,
      'belum_siap': notReadyResponse.length,
      'today_uploads': todayUploadsResponse.length,
    };
  } catch (e) {
    _logger.e('Error fetching admin stats: $e');
    return {
      'total': 0,
      'admins': 0,
      'siap_mengaji': 0,
      'selesai': 0,
      'belum_selesai': 0,
      'belum_siap': 0,
      'today_uploads': 0,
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
        .order('full_name');

    return (response as List).map((e) => e as Map<String, dynamic>).toList();
  } catch (e) {
    _logger.e('Error fetching admin members: $e');
    return [];
  }
});

final announcementsProvider = FutureProvider<List<Announcement>>((ref) async {
  try {
    final client = Supabase.instance.client;

    final response = await client
        .from('announcements')
        .select()
        .order('created_at', ascending: false)
        .limit(10);

    return (response as List)
        .map((json) => Announcement.fromJson(json))
        .toList();
  } catch (e) {
    _logger.e('Error fetching announcements: $e');
    return [];
  }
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

    final response = await client
        .from('juz_assignments')
        .select('juz_number, status')
        .order('juz_number');

    final Map<int, Map<String, int>> weeklyData = {};

    for (final item in response as List) {
      final week = item['juz_number'] as int;
      final status = item['status'] as String;

      weeklyData.putIfAbsent(week, () => {'selesai': 0, 'belum_selesai': 0});

      if (status == 'selesai') {
        weeklyData[week]!['selesai'] = weeklyData[week]!['selesai']! + 1;
      } else {
        weeklyData[week]!['belum_selesai'] = weeklyData[week]!['belum_selesai']! + 1;
      }
    }

    return weeklyData.entries
        .map((e) => {
              'week': e.key,
              'selesai': e.value['selesai'],
              'belum_selesai': e.value['belum_selesai'],
            })
        .toList();
  } catch (e) {
    _logger.e('Error fetching weekly chart data: $e');
    return [];
  }
});
