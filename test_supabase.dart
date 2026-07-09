import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';
import 'dart:io';

void main() async {
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );
  final client = Supabase.instance.client;
  try {
    final response = await client.from('periods').select();
    print('Periods: $response');
  } catch (e) {
    print('Error: $e');
  }
  exit(0);
}
