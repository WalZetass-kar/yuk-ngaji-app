import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:logger/logger.dart';

class AuthRepository {
  final SupabaseClient _client = Supabase.instance.client;
  final Logger _logger = Logger();

  Session? getCurrentSession() {
    return _client.auth.currentSession;
  }

  User? getCurrentUser() {
    return _client.auth.currentUser;
  }

  Future<AuthResponse> signIn(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      _logger.d('Sign in successful: ${response.user?.email}');
      return response;
    } catch (e) {
      _logger.e('Sign in error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
      _logger.d('Sign out successful');
    } catch (e) {
      _logger.e('Sign out error: $e');
      rethrow;
    }
  }

  Future<String> getUserRole() async {
    try {
      final user = getCurrentUser();
      if (user == null) return 'user';

      final response = await _client
          .from('users')
          .select('role')
          .eq('id', user.id)
          .single();

      return response['role'] as String? ?? 'user';
    } catch (e) {
      _logger.e('Get user role error: $e');
      return 'user';
    }
  }

  Future<AppUser?> getAppUser() async {
    try {
      final user = getCurrentUser();
      if (user == null) return null;

      final response = await _client
          .from('users')
          .select()
          .eq('id', user.id)
          .single();

      return AppUser.fromJson(response);
    } catch (e) {
      _logger.e('Get app user error: $e');
      return null;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
      _logger.d('Password reset email sent');
    } catch (e) {
      _logger.e('Password reset error: $e');
      rethrow;
    }
  }
}
