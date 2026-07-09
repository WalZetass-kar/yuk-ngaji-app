import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';
import 'package:yuk_ngaji/core/models/user_model.dart';
import 'package:logger/logger.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

final currentUserProvider = Provider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (state) {
      if (state.session != null) {
        return UserModel.fromJson({
          'id': state.session!.user.id,
          'email': state.session!.user.email,
          'full_name': state.session!.user.userMetadata?['full_name'] ?? '',
          'role': state.session!.user.userMetadata?['role'] ?? 'user',
          'nim': state.session!.user.userMetadata?['nim'] ?? '',
          'phone': state.session!.user.userMetadata?['phone'] ?? '',
          'department': state.session!.user.userMetadata?['department'] ?? '',
          'semester': state.session!.user.userMetadata?['semester'] ?? 1,
          'group_id': state.session!.user.userMetadata?['group_id'],
          'avatar_url': state.session!.user.userMetadata?['avatar_url'],
          'fcm_token': state.session!.user.userMetadata?['fcm_token'],
          'created_at': state.session!.user.createdAt,
          'updated_at': state.session!.user.updatedAt ?? state.session!.user.createdAt,
        });
      }
      return null;
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;
  final Logger _logger = Logger();

  User? get currentUser => _client.auth.currentUser;
  Session? get currentSession => _client.auth.currentSession;
  bool get isAuthenticated => currentSession != null;

  UserRole? get currentUserRole {
    final role = currentUser?.userMetadata?['role'] as String?;
    if (role != null) {
      return UserRole.fromString(role);
    }
    return null;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      _logger.d('Sign in successful: ${response.user?.id}');
      return response;
    } catch (e) {
      _logger.e('Sign in error: $e');
      rethrow;
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      final response = await _client.auth.signInWithOAuth(
        OAuthProvider.google,
      );
      _logger.d('Google sign in initiated');
      return response;
    } catch (e) {
      _logger.e('Google sign in error: $e');
      rethrow;
    }
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String nim,
    String? phone,
    String? department,
    int? semester,
    String? tipeAnggota,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'nim': nim,
          'phone': phone,
          'department': department,
          'prodi': department, // Ensure both are populated if backend expects prodi
          'semester': semester,
          'tipe_anggota': tipeAnggota ?? 'Mahasiswa',
          'role': UserRole.user.value,
        },
      );

      _logger.d('Sign up successful: ${response.user?.id}');
      return response;
    } catch (e) {
      _logger.e('Sign up error: $e');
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

  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
      _logger.d('Password reset email sent');
    } catch (e) {
      _logger.e('Reset password error: $e');
      rethrow;
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      _logger.d('Password updated successfully');
    } catch (e) {
      _logger.e('Update password error: $e');
      rethrow;
    }
  }

  Future<void> updateProfile({
    String? fullName,
    String? phone,
    String? department,
    int? semester,
    String? avatarUrl,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (fullName != null) data['full_name'] = fullName;
      if (phone != null) data['phone'] = phone;
      if (department != null) data['department'] = department;
      if (semester != null) data['semester'] = semester;
      if (avatarUrl != null) data['avatar_url'] = avatarUrl;

      await _client.auth.updateUser(
        UserAttributes(data: data),
      );

      _logger.d('Profile updated successfully');
    } catch (e) {
      _logger.e('Update profile error: $e');
      rethrow;
    }
  }

  Future<void> refreshSession() async {
    try {
      await _client.auth.refreshSession();
      _logger.d('Session refreshed successfully');
    } catch (e) {
      _logger.e('Refresh session error: $e');
      rethrow;
    }
  }

  Future<bool> verifyEmail(String token) async {
    try {
      await _client.auth.verifyOTP(
        token: token,
        type: OtpType.signup,
      );
      _logger.d('Email verified successfully');
      return true;
    } catch (e) {
      _logger.e('Verify email error: $e');
      return false;
    }
  }

  bool hasRole(UserRole requiredRole) {
    final role = currentUserRole;
    if (role == null) return false;

    if (requiredRole == UserRole.superAdmin) {
      return role == UserRole.superAdmin;
    }

    if (requiredRole == UserRole.admin) {
      return role == UserRole.admin || role == UserRole.superAdmin;
    }

    return true;
  }

  Future<void> checkPendingRegistration() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nim = prefs.getString('pending_reg_nim');
      if (nim != null && currentUser != null) {
        final prodi = prefs.getString('pending_reg_prodi') ?? '';
        final tipe = prefs.getString('pending_reg_tipe') ?? 'Mahasiswa';
        
        await _client.from('users').upsert({
          'id': currentUser!.id,
          'email': currentUser!.email,
          'full_name': currentUser!.userMetadata?['full_name'] ?? '',
          'nim': nim,
          'department': prodi,
          'prodi': prodi,
          'tipe_anggota': tipe,
          'role': UserRole.user.value,
        });
        
        await updateProfile(department: prodi); // save to metadata too

        await prefs.remove('pending_reg_nim');
        await prefs.remove('pending_reg_prodi');
        await prefs.remove('pending_reg_tipe');
      }
    } catch (e) {
      _logger.e('Failed to process pending registration: $e');
    }
  }
}
