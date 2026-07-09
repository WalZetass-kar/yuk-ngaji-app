import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:logger/logger.dart';
import 'package:yuk_ngaji/app.dart';
import 'package:yuk_ngaji/core/services/push_notification_service.dart';
import 'package:yuk_ngaji/core/services/realtime_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yuk_ngaji/features/super_admin/providers/settings_provider.dart';

final logger = Logger();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences sharedPreferences;
  try {
    sharedPreferences = await SharedPreferences.getInstance();
  } catch (e) {
    logger.e('SharedPreferences init error: $e');
  }
  try {
    await Supabase.initialize(
      url: 'https://zzzskrhruclnjwawdmsl.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp6enNrcmhydWNsbmp3YXdkbXNsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMwNDk2NTYsImV4cCI6MjA5ODYyNTY1Nn0.45Qfie-MIyLWP4ucgALd-ONdE8kq20uxLzyaSe21vR8',
    );

    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'AIzaSyB5pZrcgEGE9ZRowiYVDrC0kCWMuYKOTeQ',
          appId: '1:1067481871444:android:06845a7d1b2545eaa929c1',
          messagingSenderId: '1067481871444',
          projectId: 'yukngajilp3i',
        ),
      );
      await PushNotificationService.initialize();
    }

    await RealtimeNotificationService().initialize();
  } catch (e) {
    logger.e('Initialization error: $e');
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const YUKNGAJIApp(),
    ),
  );
}
