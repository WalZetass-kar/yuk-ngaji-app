import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/models/models.dart';

final announcementsListProvider = FutureProvider<List<Announcement>>((ref) async {
  try {
    final client = Supabase.instance.client;
    final response = await client
        .from('announcements')
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Announcement.fromJson(json))
        .toList();
  } catch (e) {
    return [];
  }
});
