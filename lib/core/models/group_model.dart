import 'package:equatable/equatable.dart';

class GroupModel extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? leaderId;
  final int memberCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Joined fields
  final String? leaderName;

  const GroupModel({
    required this.id,
    required this.name,
    this.description,
    this.leaderId,
    this.memberCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.leaderName,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      leaderId: json['leader_id'] as String?,
      memberCount: json['member_count'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      leaderName: json['users']?['full_name'] as String? ??
          json['leader_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'leader_id': leaderId,
      'member_count': memberCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  GroupModel copyWith({
    String? id,
    String? name,
    String? description,
    String? leaderId,
    int? memberCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? leaderName,
  }) {
    return GroupModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      leaderId: leaderId ?? this.leaderId,
      memberCount: memberCount ?? this.memberCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      leaderName: leaderName ?? this.leaderName,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        leaderId,
        memberCount,
        createdAt,
        updatedAt,
        leaderName,
      ];
}
