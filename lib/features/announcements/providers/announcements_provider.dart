import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/models/models.dart';

final announcementsListProvider = StreamProvider<List<Announcement>>((ref) {
  final client = Supabase.instance.client;
  return client
      .from('announcements')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false)
      .map((list) => list.map((json) => Announcement.fromJson(json)).toList());
});
