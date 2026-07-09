import 'package:equatable/equatable.dart';

class SettingsModel extends Equatable {
  final String id;
  final String appName;
  final String? appDescription;
  final String? contactEmail;
  final String? contactPhone;
  final String? contactAddress;
  final String? websiteUrl;
  final String? privacyPolicyUrl;
  final String? termsOfServiceUrl;
  final bool notificationsEnabled;
  final bool maintenanceMode;
  final String? maintenanceMessage;
  final int minPagesPerDay;
  final int maxPagesPerDay;
  final int reminderHour;
  final int reminderMinute;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SettingsModel({
    this.id = 'main',
    this.appName = 'YUK NGAJI',
    this.appDescription,
    this.contactEmail,
    this.contactPhone,
    this.contactAddress,
    this.websiteUrl,
    this.privacyPolicyUrl,
    this.termsOfServiceUrl,
    this.notificationsEnabled = true,
    this.maintenanceMode = false,
    this.maintenanceMessage,
    this.minPagesPerDay = 1,
    this.maxPagesPerDay = 20,
    this.reminderHour = 19,
    this.reminderMinute = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      id: json['id'] as String? ?? 'main',
      appName: json['app_name'] as String? ?? 'YUK NGAJI',
      appDescription: json['app_description'] as String?,
      contactEmail: json['contact_email'] as String?,
      contactPhone: json['contact_phone'] as String?,
      contactAddress: json['contact_address'] as String?,
      websiteUrl: json['website_url'] as String?,
      privacyPolicyUrl: json['privacy_policy_url'] as String?,
      termsOfServiceUrl: json['terms_of_service_url'] as String?,
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
      maintenanceMode: json['maintenance_mode'] as bool? ?? false,
      maintenanceMessage: json['maintenance_message'] as String?,
      minPagesPerDay: json['min_pages_per_day'] as int? ?? 1,
      maxPagesPerDay: json['max_pages_per_day'] as int? ?? 20,
      reminderHour: json['reminder_hour'] as int? ?? 19,
      reminderMinute: json['reminder_minute'] as int? ?? 0,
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
      'app_name': appName,
      'app_description': appDescription,
      'contact_email': contactEmail,
      'contact_phone': contactPhone,
      'contact_address': contactAddress,
      'website_url': websiteUrl,
      'privacy_policy_url': privacyPolicyUrl,
      'terms_of_service_url': termsOfServiceUrl,
      'notifications_enabled': notificationsEnabled,
      'maintenance_mode': maintenanceMode,
      'maintenance_message': maintenanceMessage,
      'min_pages_per_day': minPagesPerDay,
      'max_pages_per_day': maxPagesPerDay,
      'reminder_hour': reminderHour,
      'reminder_minute': reminderMinute,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  SettingsModel copyWith({
    String? id,
    String? appName,
    String? appDescription,
    String? contactEmail,
    String? contactPhone,
    String? contactAddress,
    String? websiteUrl,
    String? privacyPolicyUrl,
    String? termsOfServiceUrl,
    bool? notificationsEnabled,
    bool? maintenanceMode,
    String? maintenanceMessage,
    int? minPagesPerDay,
    int? maxPagesPerDay,
    int? reminderHour,
    int? reminderMinute,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SettingsModel(
      id: id ?? this.id,
      appName: appName ?? this.appName,
      appDescription: appDescription ?? this.appDescription,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      contactAddress: contactAddress ?? this.contactAddress,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      privacyPolicyUrl: privacyPolicyUrl ?? this.privacyPolicyUrl,
      termsOfServiceUrl: termsOfServiceUrl ?? this.termsOfServiceUrl,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      maintenanceMessage: maintenanceMessage ?? this.maintenanceMessage,
      minPagesPerDay: minPagesPerDay ?? this.minPagesPerDay,
      maxPagesPerDay: maxPagesPerDay ?? this.maxPagesPerDay,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        appName,
        appDescription,
        contactEmail,
        contactPhone,
        contactAddress,
        websiteUrl,
        privacyPolicyUrl,
        termsOfServiceUrl,
        notificationsEnabled,
        maintenanceMode,
        maintenanceMessage,
        minPagesPerDay,
        maxPagesPerDay,
        reminderHour,
        reminderMinute,
        createdAt,
        updatedAt,
      ];
}
