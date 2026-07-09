import 'package:equatable/equatable.dart';

class JuzAssignmentModel extends Equatable {
  final String id;
  final String periodId;
  final String userId;
  final int juzNumber;
  final int? startPage;
  final int? endPage;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Joined fields
  final String? userName;
  final String? userEmail;
  final String? periodName;

  const JuzAssignmentModel({
    required this.id,
    required this.periodId,
    required this.userId,
    required this.juzNumber,
    this.startPage,
    this.endPage,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
    this.userName,
    this.userEmail,
    this.periodName,
  });

  factory JuzAssignmentModel.fromJson(Map<String, dynamic> json) {
    return JuzAssignmentModel(
      id: json['id'] as String,
      periodId: json['period_id'] as String,
      userId: json['user_id'] as String,
      juzNumber: json['juz_number'] as int,
      startPage: json['start_page'] as int?,
      endPage: json['end_page'] as int?,
      isCompleted: json['is_completed'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      userName: json['users']?['full_name'] as String? ??
          json['user_name'] as String?,
      userEmail: json['users']?['email'] as String? ??
          json['user_email'] as String?,
      periodName: json['periods']?['name'] as String? ??
          json['period_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'period_id': periodId,
      'user_id': userId,
      'juz_number': juzNumber,
      'start_page': startPage,
      'end_page': endPage,
      'is_completed': isCompleted,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  JuzAssignmentModel copyWith({
    String? id,
    String? periodId,
    String? userId,
    int? juzNumber,
    int? startPage,
    int? endPage,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userName,
    String? userEmail,
    String? periodName,
  }) {
    return JuzAssignmentModel(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      userId: userId ?? this.userId,
      juzNumber: juzNumber ?? this.juzNumber,
      startPage: startPage ?? this.startPage,
      endPage: endPage ?? this.endPage,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      periodName: periodName ?? this.periodName,
    );
  }

  int get totalPages {
    if (startPage == null || endPage == null) return 0;
    return endPage! - startPage! + 1;
  }

  @override
  List<Object?> get props => [
        id,
        periodId,
        userId,
        juzNumber,
        startPage,
        endPage,
        isCompleted,
        createdAt,
        updatedAt,
        userName,
        userEmail,
        periodName,
      ];
}
