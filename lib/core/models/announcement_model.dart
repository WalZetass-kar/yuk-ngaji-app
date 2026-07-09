import 'package:equatable/equatable.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';

class AnnouncementModel extends Equatable {
  final String id;
  final String title;
  final String content;
  final String? imageUrl;
  final AnnouncementStatus status;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Joined fields
  final String? creatorName;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    this.status = AnnouncementStatus.draft,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.creatorName,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      imageUrl: json['image_url'] as String?,
      status: AnnouncementStatus.fromString(
          json['status'] as String? ?? 'draft'),
      createdBy: json['created_by'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      creatorName: json['users']?['full_name'] as String? ??
          json['creator_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'image_url': imageUrl,
      'status': status.value,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  AnnouncementModel copyWith({
    String? id,
    String? title,
    String? content,
    String? imageUrl,
    AnnouncementStatus? status,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? creatorName,
  }) {
    return AnnouncementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      creatorName: creatorName ?? this.creatorName,
    );
  }

  bool get isPublished => status == AnnouncementStatus.published;
  bool get isDraft => status == AnnouncementStatus.draft;
  bool get isArchived => status == AnnouncementStatus.archived;

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        imageUrl,
        status,
        createdBy,
        createdAt,
        updatedAt,
        creatorName,
      ];
}
