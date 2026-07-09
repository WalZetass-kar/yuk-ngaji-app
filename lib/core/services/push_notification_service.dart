import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:yuk_ngaji/core/constants/firebase_key.dart';

class PushNotificationService {
  static final _firebaseMessaging = FirebaseMessaging.instance;
  static final _supabase = Supabase.instance.client;

  static Future<void> initialize() async {
    await _firebaseMessaging.requestPermission();
    final token = await _firebaseMessaging.getToken();
    if (token != null) {
      _saveTokenToDatabase(token);
    }
    
    FirebaseMessaging.instance.onTokenRefresh.listen(_saveTokenToDatabase);

    // Save token when user logs in
    _supabase.auth.onAuthStateChange.listen((data) async {
      if (data.event == AuthChangeEvent.signedIn || data.event == AuthChangeEvent.initialSession) {
        if (token != null) {
          await _saveTokenToDatabase(token);
        }
      }
    });
  }

  static Future<void> _saveTokenToDatabase(String token) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId != null) {
      try {
        await _supabase.from('users').update({'fcm_token': token}).eq('id', userId);
      } catch (e) {
        // Handle error silently
      }
    }
  }

  static Future<void> sendPushNotification({
    required String targetFcmToken,
    required String title,
    required String body,
  }) async {
    final credentials = ServiceAccountCredentials.fromJson(firebaseAdminKey);
    final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];

    final client = await clientViaServiceAccount(credentials, scopes);
    
    final payload = {
      'message': {
        'token': targetFcmToken,
        'notification': {
          'title': title,
          'body': body,
        },
        'data': {
          'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        },
      }
    };

    try {
      final response = await client.post(
        Uri.parse('https://fcm.googleapis.com/v1/projects/yukngajilp3i/messages:send'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );
      if (response.statusCode != 200) {
        throw Exception('FCM Send Error: \${response.body}');
      }
    } finally {
      client.close();
    }
  }
}
