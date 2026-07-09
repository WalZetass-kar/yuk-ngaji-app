import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/services/auth_service.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

export 'package:yuk_ngaji/core/services/auth_service.dart'
    show authStateProvider, currentUserProvider;

final authRepositoryProvider = Provider<AuthService>((ref) {
  return ref.watch(authServiceProvider);
});

final userRoleProvider = Provider<UserRole>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.role ?? UserRole.user;
});

final isLoggedInProvider = Provider<bool>((ref) {
  final session = Supabase.instance.client.auth.currentSession;
  return session != null;
});
