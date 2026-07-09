import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:yuk_ngaji/core/services/auth_service.dart';

final historyProvider = FutureProvider<List<WeekAssignment>>((ref) async {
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
    return [];
  }
});

final historyFilterProvider = StateProvider<String>((ref) => 'Semua');
