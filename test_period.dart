import 'package:supabase/supabase.dart';

void main() async {
  final supabase = SupabaseClient(
    'https://zzzskrhruclnjwawdmsl.supabase.co',
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp6enNrcmhydWNsbmp3YXdkbXNsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMwNDk2NTYsImV4cCI6MjA5ODYyNTY1Nn0.45Qfie-MIyLWP4ucgALd-ONdE8kq20uxLzyaSe21vR8'
  );

  try {
    print('Testing insert period with active...');
    await supabase.from('periods').insert({
      'id': 'e8093108-a537-4d76-bc33-89b52a5c5dc0',
      'name': 'Test Period',
      'start_date': DateTime.now().toIso8601String(),
      'end_date': DateTime.now().add(Duration(days: 7)).toIso8601String(),
      'status': 'active',
    });
    print('Insert period success!');
  } catch (e) {
    print('Insert period failed: $e');
  }
}
