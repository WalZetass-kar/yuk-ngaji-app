import 'package:yuk_ngaji/core/constants/app_constants.dart';

export 'package:yuk_ngaji/core/constants/app_constants.dart' show UserRole;

class AppUser {
  final String id;
  final String email;
  final String name;
  final String nim;
  final String programStudi;
  final String kelas;
  final String kelompok;
  final UserRole role;
  final String? avatarUrl;

  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    required this.nim,
    required this.programStudi,
    required this.kelas,
    required this.kelompok,
    required this.role,
    this.avatarUrl,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String? ?? '',
      nim: json['nim'] as String? ?? '',
      programStudi: json['program_studi'] as String? ?? '',
      kelas: json['kelas'] as String? ?? '',
      kelompok: json['kelompok'] as String? ?? '',
      role: UserRole.fromString(json['role'] as String? ?? 'user'),
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'nim': nim,
      'program_studi': programStudi,
      'kelas': kelas,
      'kelompok': kelompok,
      'role': role.value,
      'avatar_url': avatarUrl,
    };
  }
}

class Periode {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  const Periode({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.isActive,
  });

  factory Periode.fromJson(Map<String, dynamic> json) {
    return Periode(
      id: json['id'] as String,
      name: json['name'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      isActive: json['status'] == 'active' || json['is_active'] == true,
    );
  }
}

class WeekAssignment {
  final String id;
  final int weekNumber;
  final int juzNumber;
  final String status;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? adminNote;
  final String? proofUrl;
  final DateTime? readyAt;
  final DateTime? completedAt;

  const WeekAssignment({
    required this.id,
    required this.weekNumber,
    required this.juzNumber,
    required this.status,
    this.startDate,
    this.endDate,
    this.adminNote,
    this.proofUrl,
    this.readyAt,
    this.completedAt,
  });

  factory WeekAssignment.fromJson(Map<String, dynamic> json) {
    return WeekAssignment(
      id: json['id'] as String,
      weekNumber: json['week_number'] as int? ?? json['juz_number'] as int? ?? 0,
      juzNumber: json['juz_number'] as int,
      status: json['status'] as String? ?? 'belum_siap',
      startDate: json['start_date'] != null ? DateTime.tryParse(json['start_date'] as String) : null,
      endDate: json['end_date'] != null ? DateTime.tryParse(json['end_date'] as String) : null,
      adminNote: json['admin_note'] as String?,
      proofUrl: json['proof_url'] as String?,
      readyAt: json['ready_at'] != null ? DateTime.tryParse(json['ready_at'] as String) : null,
      completedAt: json['completed_at'] != null ? DateTime.tryParse(json['completed_at'] as String) : null,
    );
  }
}

class Announcement {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final String? authorName;

  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.authorName,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      authorName: json['author_name'] as String?,
    );
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final String? type;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
    this.type,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      isRead: json['is_read'] as bool? ?? false,
      type: json['type'] as String?,
    );
  }
}

class ActivityLog {
  final String id;
  final String adminId;
  final String adminName;
  final String action;
  final String description;
  final DateTime createdAt;

  const ActivityLog({
    required this.id,
    required this.adminId,
    required this.adminName,
    required this.action,
    required this.description,
    required this.createdAt,
  });

  factory ActivityLog.fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      id: json['id'] as String,
      adminId: json['admin_id'] as String,
      adminName: json['admin_name'] as String? ?? 'Admin',
      action: json['action'] as String,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
