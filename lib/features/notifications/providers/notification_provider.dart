import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:yuk_ngaji/core/services/auth_service.dart';

final notificationHistoryProvider = FutureProvider<List<NotificationItem>>((ref) async {
  try {
    final client = Supabase.instance.client;
    final user = ref.watch(currentUserProvider);
    if (user == null) return [];

    final response = await client
        .from('notifications')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .limit(50);

    return (response as List)
        .map((json) => NotificationItem.fromJson(json))
        .toList();
  } catch (e) {
    return [];
  }
});

final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  try {
    final client = Supabase.instance.client;
    final user = ref.watch(currentUserProvider);
    if (user == null) return 0;

    final response = await client
        .from('notifications')
        .select('id')
        .eq('user_id', user.id)
        .eq('is_read', false);

    return (response as List).length;
  } catch (e) {
    return 0;
  }
});

final markNotificationReadProvider = FutureProvider.family<bool, String>((
  ref,
  notificationId,
) async {
  try {
    final client = Supabase.instance.client;
    await client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);

    ref.invalidate(notificationHistoryProvider);
    ref.invalidate(unreadNotificationCountProvider);
    return true;
  } catch (e) {
    return false;
  }
});

final markAllNotificationsReadProvider = FutureProvider<bool>((ref) async {
  try {
    final client = Supabase.instance.client;
    final user = ref.watch(currentUserProvider);
    if (user == null) return false;

    await client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', user.id)
        .eq('is_read', false);

    ref.invalidate(notificationHistoryProvider);
    ref.invalidate(unreadNotificationCountProvider);
    return true;
  } catch (e) {
    return false;
  }
});
