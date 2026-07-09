import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';

class RealtimeNotificationService {
  static final RealtimeNotificationService _instance =
      RealtimeNotificationService._internal();
  factory RealtimeNotificationService() => _instance;
  RealtimeNotificationService._internal();

  final SupabaseClient _client = Supabase.instance.client;
  final Logger _logger = Logger();
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  RealtimeChannel? _channel;
  StreamSubscription? _subscription;
  final StreamController<Map<String, dynamic>> _notificationController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get onNotification =>
      _notificationController.stream;

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        _logger.d('Notification tapped: ${details.payload}');
      },
    );

    _isInitialized = true;
    _logger.d('RealtimeNotificationService initialized');
  }

  void subscribe(String userId) {
    _unsubscribe();

    _channel = _client
        .channel('notifications-$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) async {
            _logger.d('New notification: ${payload.newRecord}');
            final data = payload.newRecord;
            _notificationController.add(data);
            await _showLocalNotification(data);
          },
        )
        .subscribe();

    _logger.d('Subscribed to notifications for user: $userId');
  }

  void _unsubscribe() {
    _subscription?.cancel();
    _subscription = null;
    if (_channel != null) {
      _client.removeChannel(_channel!);
      _channel = null;
    }
  }

  Future<void> _showLocalNotification(Map<String, dynamic> data) async {
    final title = data['title'] as String? ?? 'Yuk Ngaji';
    final body = data['body'] as String? ?? '';

    const androidDetails = AndroidNotificationDetails(
      'yuk_ngaji_channel',
      'Yuk Ngaji Notifications',
      channelDescription: 'Notifikasi dari aplikasi Yuk Ngaji',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const details = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      details,
    );
  }

  Future<void> markAsRead(String notificationId) async {
    await _client
        .from('notifications')
        .update({'is_read': true}).eq('id', notificationId);
  }

  Future<void> markAllAsRead(String userId) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }

  void dispose() {
    _unsubscribe();
    _notificationController.close();
  }
}
