import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/models/models.dart';

part 'activity_log_provider.g.dart';

@riverpod
Future<List<ActivityLog>> activityLogs(ActivityLogsRef ref) async {
  final supabase = Supabase.instance.client;
  
  try {
    final response = await supabase
        .from('activity_logs')
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map((e) => ActivityLog.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    // Return empty list if table not exists or error
    return [];
  }
}
