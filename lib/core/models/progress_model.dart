import 'package:equatable/equatable.dart';

class ProgressModel extends Equatable {
  final String id;
  final String userId;
  final String periodId;
  final String juzAssignmentId;
  final int fromPage;
  final int toPage;
  final int pageCount;
  final String? notes;
  final String? imageUrl;
  final String status;
  final String? reviewedBy;
  final String? reviewNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Joined fields
  final String? userName;
  final String? periodName;
  final int? juzNumber;

  const ProgressModel({
    required this.id,
    required this.userId,
    required this.periodId,
    required this.juzAssignmentId,
    required this.fromPage,
    required this.toPage,
    required this.pageCount,
    this.notes,
    this.imageUrl,
    this.status = 'pending',
    this.reviewedBy,
    this.reviewNotes,
    required this.createdAt,
    required this.updatedAt,
    this.userName,
    this.periodName,
    this.juzNumber,
  });

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    return ProgressModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      periodId: json['period_id'] as String,
      juzAssignmentId: json['juz_assignment_id'] as String,
      fromPage: json['from_page'] as int,
      toPage: json['to_page'] as int,
      pageCount: json['page_count'] as int,
      notes: json['notes'] as String?,
      imageUrl: json['image_url'] as String?,
      status: json['status'] as String? ?? 'pending',
      reviewedBy: json['reviewed_by'] as String?,
      reviewNotes: json['review_notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      userName: json['users']?['full_name'] as String? ??
          json['user_name'] as String?,
      periodName: json['periods']?['name'] as String? ??
          json['period_name'] as String?,
      juzNumber: json['juz_assignments']?['juz_number'] as int? ??
          json['juz_number'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'period_id': periodId,
      'juz_assignment_id': juzAssignmentId,
      'from_page': fromPage,
      'to_page': toPage,
      'page_count': pageCount,
      'notes': notes,
      'image_url': imageUrl,
      'status': status,
      'reviewed_by': reviewedBy,
      'review_notes': reviewNotes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ProgressModel copyWith({
    String? id,
    String? userId,
    String? periodId,
    String? juzAssignmentId,
    int? fromPage,
    int? toPage,
    int? pageCount,
    String? notes,
    String? imageUrl,
    String? status,
    String? reviewedBy,
    String? reviewNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userName,
    String? periodName,
    int? juzNumber,
  }) {
    return ProgressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      periodId: periodId ?? this.periodId,
      juzAssignmentId: juzAssignmentId ?? this.juzAssignmentId,
      fromPage: fromPage ?? this.fromPage,
      toPage: toPage ?? this.toPage,
      pageCount: pageCount ?? this.pageCount,
      notes: notes ?? this.notes,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userName: userName ?? this.userName,
      periodName: periodName ?? this.periodName,
      juzNumber: juzNumber ?? this.juzNumber,
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  @override
  List<Object?> get props => [
        id,
        userId,
        periodId,
        juzAssignmentId,
        fromPage,
        toPage,
        pageCount,
        notes,
        imageUrl,
        status,
        reviewedBy,
        reviewNotes,
        createdAt,
        updatedAt,
        userName,
        periodName,
        juzNumber,
      ];
}
