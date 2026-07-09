class AppConstants {
  AppConstants._();

  static const String baseUrl = 'https://your-project.supabase.co';
  static const String supabaseAnonKey = 'your-anon-key';

  static const int pageSize = 20;
  static const int maxRetryAttempts = 3;
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration debounceDuration = Duration(milliseconds: 500);
  static const Duration cacheExpiry = Duration(hours: 24);

  static const double defaultBorderRadius = 12.0;
  static const double smallBorderRadius = 8.0;
  static const double largeBorderRadius = 16.0;
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultElevation = 2.0;
  static const double defaultIconSize = 24.0;
  static const double defaultAvatarSize = 48.0;
  static const double defaultButtonHeight = 48.0;

  static const int totalJuz = 30;
  static const int totalPages = 604;
  static const int totalPagesPerJuz = 20;

  static const String userTable = 'users';
  static const String periodsTable = 'periods';
  static const String juzAssignmentsTable = 'juz_assignments';
  static const String announcementsTable = 'announcements';
  static const String notificationsTable = 'notifications';
  static const String progressTable = 'progress';
  static const String groupsTable = 'groups';
  static const String settingsTable = 'settings';

  static const String fcmTopicPrefix = 'yuk_ngaji_';
}

enum UserRole {
  user('user', 'User'),
  admin('admin', 'Admin'),
  superAdmin('super_admin', 'Super Admin');

  final String value;
  final String label;
  const UserRole(this.value, this.label);

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.user,
    );
  }
}

enum PeriodStatus {
  upcoming('upcoming', 'Mendatang'),
  active('active', 'Aktif'),
  completed('completed', 'Selesai');

  final String value;
  final String label;
  const PeriodStatus(this.value, this.label);

  static PeriodStatus fromString(String value) {
    return PeriodStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => PeriodStatus.upcoming,
    );
  }
}

enum TaskStatus {
  pending('pending', 'Pending'),
  inProgress('in_progress', 'Berlangsung'),
  completed('completed', 'Selesai'),
  overdue('overdue', 'Terlambat');

  final String value;
  final String label;
  const TaskStatus(this.value, this.label);

  static TaskStatus fromString(String value) {
    return TaskStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => TaskStatus.pending,
    );
  }
}

enum AnnouncementStatus {
  draft('draft', 'Draft'),
  published('published', 'Diterbitkan'),
  archived('archived', 'Diarsipkan');

  final String value;
  final String label;
  const AnnouncementStatus(this.value, this.label);

  static AnnouncementStatus fromString(String value) {
    return AnnouncementStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => AnnouncementStatus.draft,
    );
  }
}

enum NotificationType {
  taskAssigned('task_assigned', 'Tugas Diberikan'),
  progressReviewed('progress_reviewed', 'Progress Ditinjau'),
  announcement('announcement', 'Pengumuman'),
  reminder('reminder', 'Pengingat'),
  system('system', 'Sistem');

  final String value;
  final String label;
  const NotificationType(this.value, this.label);

  static NotificationType fromString(String value) {
    return NotificationType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => NotificationType.system,
    );
  }
}

enum SortOrder {
  asc('asc', 'Menaik'),
  desc('desc', 'Menurun');

  final String value;
  final String label;
  const SortOrder(this.value, this.label);
}

enum ReportType {
  weekly('weekly', 'Mingguan'),
  monthly('monthly', 'Bulanan'),
  overall('overall', 'Keseluruhan');

  final String value;
  final String label;
  const ReportType(this.value, this.label);
}

class AssetPaths {
  AssetPaths._();

  static const String logo = 'assets/images/logo.png';
  static const String splashBackground = 'assets/images/splash_bg.png';
  static const String emptyState = 'assets/images/empty_state.png';
  static const String errorState = 'assets/images/error_state.png';
  static const String noInternet = 'assets/images/no_internet.png';
  static const String avatarPlaceholder = 'assets/images/avatar_placeholder.png';

  static const String iconDashboard = 'assets/icons/dashboard.svg';
  static const String iconTasks = 'assets/icons/tasks.svg';
  static const String iconHistory = 'assets/icons/history.svg';
  static const String iconAnnouncements = 'assets/icons/announcements.svg';
  static const String iconProfile = 'assets/icons/profile.svg';
  static const String iconSettings = 'assets/icons/settings.svg';
  static const String iconNotifications = 'assets/icons/notifications.svg';
  static const String iconSearch = 'assets/icons/search.svg';
  static const String iconFilter = 'assets/icons/filter.svg';
  static const String iconSort = 'assets/icons/sort.svg';

  static const String animationLoading = 'assets/animations/loading.json';
  static const String animationSuccess = 'assets/animations/success.json';
  static const String animationError = 'assets/animations/error.json';
  static const String animationEmpty = 'assets/animations/empty.json';
  static const String animationQuran = 'assets/animations/quran.json';
}

class RegexPatterns {
  RegexPatterns._();

  static final RegExp email = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp phone = RegExp(
    r'^[0-9]{10,13}$',
  );

  static final RegExp nim = RegExp(
    r'^[0-9]{8,12}$',
  );

  static final RegExp password = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d@$!%*?&]{8,}$',
  );

  static final RegExp name = RegExp(
    r'^[a-zA-Z\s]{2,50}$',
  );
}
