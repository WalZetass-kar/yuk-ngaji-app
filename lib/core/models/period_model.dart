import 'package:equatable/equatable.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';

class PeriodModel extends Equatable {
  final String id;
  final String name;
  final String? description;
  final DateTime startDate;
  final DateTime endDate;
  final PeriodStatus status;
  final int totalPagesTarget;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PeriodModel({
    required this.id,
    required this.name,
    this.description,
    required this.startDate,
    required this.endDate,
    this.status = PeriodStatus.upcoming,
    this.totalPagesTarget = 604,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PeriodModel.fromJson(Map<String, dynamic> json) {
    return PeriodModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      status: PeriodStatus.fromString(json['status'] as String? ?? 'upcoming'),
      totalPagesTarget: json['total_pages_target'] as int? ?? 604,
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
      'name': name,
      'description': description,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'status': status.value,
      'total_pages_target': totalPagesTarget,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  PeriodModel copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    PeriodStatus? status,
    int? totalPagesTarget,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PeriodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      totalPagesTarget: totalPagesTarget ?? this.totalPagesTarget,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isActive => status == PeriodStatus.active;
  bool get isUpcoming => status == PeriodStatus.upcoming;
  bool get isCompleted => status == PeriodStatus.completed;

  bool get isWithinPeriod {
    final now = DateTime.now();
    return now.isAfter(startDate.subtract(const Duration(days: 1))) &&
        now.isBefore(endDate.add(const Duration(days: 1)));
  }

  int get durationInDays {
    return endDate.difference(startDate).inDays + 1;
  }

  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays + 1;
  }

  int get daysPassed {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 0;
    if (now.isAfter(endDate)) return durationInDays;
    return now.difference(startDate).inDays + 1;
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        startDate,
        endDate,
        status,
        totalPagesTarget,
        createdAt,
        updatedAt,
      ];
}
