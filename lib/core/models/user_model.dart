import 'package:equatable/equatable.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';

class UserModel extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final String? nim;
  final String? phone;
  final String? department;
  final int? semester;
  final String? groupId;
  final String? avatarUrl;
  final String? fcmToken;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.role = UserRole.user,
    this.nim,
    this.phone,
    this.department,
    this.semester,
    this.groupId,
    this.avatarUrl,
    this.fcmToken,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String? ?? '',
      role: UserRole.fromString(json['role'] as String? ?? 'user'),
      nim: json['nim'] as String?,
      phone: json['phone'] as String?,
      department: json['department'] as String?,
      semester: json['semester'] as int?,
      groupId: json['group_id'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      fcmToken: json['fcm_token'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role.value,
      'nim': nim,
      'phone': phone,
      'department': department,
      'semester': semester,
      'group_id': groupId,
      'avatar_url': avatarUrl,
      'fcm_token': fcmToken,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    UserRole? role,
    String? nim,
    String? phone,
    String? department,
    int? semester,
    String? groupId,
    String? avatarUrl,
    String? fcmToken,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      nim: nim ?? this.nim,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      groupId: groupId ?? this.groupId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isAdmin => role == UserRole.admin || role == UserRole.superAdmin;
  bool get isSuperAdmin => role == UserRole.superAdmin;

  String get initials {
    if (fullName.isEmpty) return '?';
    final parts = fullName.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  @override
  List<Object?> get props => [
        id,
        email,
        fullName,
        role,
        nim,
        phone,
        department,
        semester,
        groupId,
        avatarUrl,
        fcmToken,
        createdAt,
        updatedAt,
      ];
}
