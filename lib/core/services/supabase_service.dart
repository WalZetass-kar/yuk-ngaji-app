import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';
import 'package:logger/logger.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService(ref.read(supabaseClientProvider));
});

class SupabaseService {
  final SupabaseClient _client;
  final Logger _logger = Logger();

  SupabaseService(this._client);

  SupabaseClient get client => _client;

  // User operations
  Future<List<Map<String, dynamic>>> getUsers({
    int? limit,
    int? offset,
    String? search,
    String? role,
  }) async {
    try {
      var query = _client.from(AppConstants.userTable).select();

      if (search != null && search.isNotEmpty) {
        query = query.or('full_name.ilike.%$search%,email.ilike.%$search%,nim.ilike.%$search%');
      }

      if (role != null) {
        query = query.eq('role', role);
      }

      if (offset != null) {
        query = query.range(offset, offset + (limit ?? AppConstants.pageSize) - 1);
      } else if (limit != null) {
        query = query.limit(limit);
      }

      return await query.order('created_at', ascending: false);
    } catch (e) {
      _logger.e('Error getting users: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getUserById(String id) async {
    try {
      final response = await _client
          .from(AppConstants.userTable)
          .select()
          .eq('id', id)
          .single();
      return response;
    } catch (e) {
      _logger.e('Error getting user by id: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getUserByEmail(String email) async {
    try {
      final response = await _client
          .from(AppConstants.userTable)
          .select()
          .eq('email', email)
          .single();
      return response;
    } catch (e) {
      _logger.e('Error getting user by email: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> userData) async {
    try {
      final response = await _client
          .from(AppConstants.userTable)
          .insert(userData)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error creating user: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateUser(String id, Map<String, dynamic> userData) async {
    try {
      final response = await _client
          .from(AppConstants.userTable)
          .update(userData)
          .eq('id', id)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error updating user: $e');
      rethrow;
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await _client.from(AppConstants.userTable).delete().eq('id', id);
    } catch (e) {
      _logger.e('Error deleting user: $e');
      rethrow;
    }
  }

  // Period operations
  Future<List<Map<String, dynamic>>> getPeriods({
    String? status,
    int? limit,
    int? offset,
  }) async {
    try {
      var query = _client.from(AppConstants.periodsTable).select();

      if (status != null) {
        query = query.eq('status', status);
      }

      if (offset != null) {
        query = query.range(offset, offset + (limit ?? AppConstants.pageSize) - 1);
      } else if (limit != null) {
        query = query.limit(limit);
      }

      return await query.order('start_date', ascending: false);
    } catch (e) {
      _logger.e('Error getting periods: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getPeriodById(String id) async {
    try {
      final response = await _client
          .from(AppConstants.periodsTable)
          .select()
          .eq('id', id)
          .single();
      return response;
    } catch (e) {
      _logger.e('Error getting period by id: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createPeriod(Map<String, dynamic> periodData) async {
    try {
      final response = await _client
          .from(AppConstants.periodsTable)
          .insert(periodData)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error creating period: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updatePeriod(String id, Map<String, dynamic> periodData) async {
    try {
      final response = await _client
          .from(AppConstants.periodsTable)
          .update(periodData)
          .eq('id', id)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error updating period: $e');
      rethrow;
    }
  }

  Future<void> deletePeriod(String id) async {
    try {
      await _client.from(AppConstants.periodsTable).delete().eq('id', id);
    } catch (e) {
      _logger.e('Error deleting period: $e');
      rethrow;
    }
  }

  // Juz Assignment operations
  Future<List<Map<String, dynamic>>> getJuzAssignments({
    String? periodId,
    String? userId,
    int? juzNumber,
  }) async {
    try {
      var query = _client.from(AppConstants.juzAssignmentsTable).select();

      if (periodId != null) {
        query = query.eq('period_id', periodId);
      }
      if (userId != null) {
        query = query.eq('user_id', userId);
      }
      if (juzNumber != null) {
        query = query.eq('juz_number', juzNumber);
      }

      return await query.order('juz_number', ascending: true);
    } catch (e) {
      _logger.e('Error getting juz assignments: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createJuzAssignment(Map<String, dynamic> assignmentData) async {
    try {
      final response = await _client
          .from(AppConstants.juzAssignmentsTable)
          .insert(assignmentData)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error creating juz assignment: $e');
      rethrow;
    }
  }

  Future<void> deleteJuzAssignment(String id) async {
    try {
      await _client.from(AppConstants.juzAssignmentsTable).delete().eq('id', id);
    } catch (e) {
      _logger.e('Error deleting juz assignment: $e');
      rethrow;
    }
  }

  // Announcement operations
  Future<List<Map<String, dynamic>>> getAnnouncements({
    String? status,
    int? limit,
    int? offset,
  }) async {
    try {
      var query = _client.from(AppConstants.announcementsTable).select();

      if (status != null) {
        query = query.eq('status', status);
      }

      if (offset != null) {
        query = query.range(offset, offset + (limit ?? AppConstants.pageSize) - 1);
      } else if (limit != null) {
        query = query.limit(limit);
      }

      return await query.order('created_at', ascending: false);
    } catch (e) {
      _logger.e('Error getting announcements: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getAnnouncementById(String id) async {
    try {
      final response = await _client
          .from(AppConstants.announcementsTable)
          .select()
          .eq('id', id)
          .single();
      return response;
    } catch (e) {
      _logger.e('Error getting announcement by id: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createAnnouncement(Map<String, dynamic> announcementData) async {
    try {
      final response = await _client
          .from(AppConstants.announcementsTable)
          .insert(announcementData)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error creating announcement: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateAnnouncement(String id, Map<String, dynamic> announcementData) async {
    try {
      final response = await _client
          .from(AppConstants.announcementsTable)
          .update(announcementData)
          .eq('id', id)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error updating announcement: $e');
      rethrow;
    }
  }

  Future<void> deleteAnnouncement(String id) async {
    try {
      await _client.from(AppConstants.announcementsTable).delete().eq('id', id);
    } catch (e) {
      _logger.e('Error deleting announcement: $e');
      rethrow;
    }
  }

  // Progress operations
  Future<List<Map<String, dynamic>>> getProgress({
    String? userId,
    String? periodId,
    String? juzAssignmentId,
    int? limit,
    int? offset,
  }) async {
    try {
      var query = _client.from(AppConstants.progressTable).select();

      if (userId != null) {
        query = query.eq('user_id', userId);
      }
      if (periodId != null) {
        query = query.eq('period_id', periodId);
      }
      if (juzAssignmentId != null) {
        query = query.eq('juz_assignment_id', juzAssignmentId);
      }

      if (offset != null) {
        query = query.range(offset, offset + (limit ?? AppConstants.pageSize) - 1);
      } else if (limit != null) {
        query = query.limit(limit);
      }

      return await query.order('created_at', ascending: false);
    } catch (e) {
      _logger.e('Error getting progress: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createProgress(Map<String, dynamic> progressData) async {
    try {
      final response = await _client
          .from(AppConstants.progressTable)
          .insert(progressData)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error creating progress: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateProgress(String id, Map<String, dynamic> progressData) async {
    try {
      final response = await _client
          .from(AppConstants.progressTable)
          .update(progressData)
          .eq('id', id)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error updating progress: $e');
      rethrow;
    }
  }

  // Notification operations
  Future<List<Map<String, dynamic>>> getNotifications({
    String? userId,
    bool? isRead,
    int? limit,
    int? offset,
  }) async {
    try {
      var query = _client.from(AppConstants.notificationsTable).select();

      if (userId != null) {
        query = query.eq('user_id', userId);
      }
      if (isRead != null) {
        query = query.eq('is_read', isRead);
      }

      if (offset != null) {
        query = query.range(offset, offset + (limit ?? AppConstants.pageSize) - 1);
      } else if (limit != null) {
        query = query.limit(limit);
      }

      return await query.order('created_at', ascending: false);
    } catch (e) {
      _logger.e('Error getting notifications: $e');
      rethrow;
    }
  }

  Future<void> markNotificationAsRead(String id) async {
    try {
      await _client
          .from(AppConstants.notificationsTable)
          .update({'is_read': true})
          .eq('id', id);
    } catch (e) {
      _logger.e('Error marking notification as read: $e');
      rethrow;
    }
  }

  Future<void> markAllNotificationsAsRead(String userId) async {
    try {
      await _client
          .from(AppConstants.notificationsTable)
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (e) {
      _logger.e('Error marking all notifications as read: $e');
      rethrow;
    }
  }

  // Group operations
  Future<List<Map<String, dynamic>>> getGroups({
    int? limit,
    int? offset,
  }) async {
    try {
      var query = _client.from(AppConstants.groupsTable).select();

      if (offset != null) {
        query = query.range(offset, offset + (limit ?? AppConstants.pageSize) - 1);
      } else if (limit != null) {
        query = query.limit(limit);
      }

      return await query.order('name', ascending: true);
    } catch (e) {
      _logger.e('Error getting groups: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createGroup(Map<String, dynamic> groupData) async {
    try {
      final response = await _client
          .from(AppConstants.groupsTable)
          .insert(groupData)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error creating group: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateGroup(String id, Map<String, dynamic> groupData) async {
    try {
      final response = await _client
          .from(AppConstants.groupsTable)
          .update(groupData)
          .eq('id', id)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error updating group: $e');
      rethrow;
    }
  }

  Future<void> deleteGroup(String id) async {
    try {
      await _client.from(AppConstants.groupsTable).delete().eq('id', id);
    } catch (e) {
      _logger.e('Error deleting group: $e');
      rethrow;
    }
  }

  // Settings operations
  Future<Map<String, dynamic>> getSettings() async {
    try {
      final response = await _client
          .from(AppConstants.settingsTable)
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error getting settings: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> settingsData) async {
    try {
      final response = await _client
          .from(AppConstants.settingsTable)
          .update(settingsData)
          .eq('id', 'main')
          .select()
          .single();
      return response;
    } catch (e) {
      _logger.e('Error updating settings: $e');
      rethrow;
    }
  }

  // Statistics
  Future<Map<String, dynamic>> getUserStatistics(String userId, String periodId) async {
    try {
      final progress = await _client
          .from(AppConstants.progressTable)
          .select('page_count')
          .eq('user_id', userId)
          .eq('period_id', periodId);

      final totalPages = progress.fold<int>(0, (sum, p) => sum + (p['page_count'] as int? ?? 0));

      return {
        'total_pages': totalPages,
        'total_sessions': progress.length,
      };
    } catch (e) {
      _logger.e('Error getting user statistics: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getLeaderboard(String periodId, {int limit = 10}) async {
    try {
      final response = await _client.rpc('get_leaderboard', params: {
        'p_period_id': periodId,
        'p_limit': limit,
      });
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      _logger.e('Error getting leaderboard: $e');
      rethrow;
    }
  }

  // FCM Token operations
  Future<void> updateFcmToken(String userId, String token) async {
    try {
      await _client
          .from(AppConstants.userTable)
          .update({'fcm_token': token})
          .eq('id', userId);
    } catch (e) {
      _logger.e('Error updating FCM token: $e');
      rethrow;
    }
  }
}
