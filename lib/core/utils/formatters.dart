import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final DateFormat _fullDate = DateFormat('dd MMMM yyyy', 'id_ID');
  static final DateFormat _shortDate = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _dayDate = DateFormat('EEEE, dd MMMM yyyy', 'id_ID');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy', 'id_ID');
  static final DateFormat _time = DateFormat('HH:mm', 'id_ID');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy HH:mm', 'id_ID');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');
  static final NumberFormat _number = NumberFormat('#,##0', 'id_ID');
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );
  static final NumberFormat _percent = NumberFormat.percentPattern('id_ID');

  static String formatFullDate(DateTime date) {
    return _fullDate.format(date);
  }

  static String formatShortDate(DateTime date) {
    return _shortDate.format(date);
  }

  static String formatDayDate(DateTime date) {
    return _dayDate.format(date);
  }

  static String formatMonthYear(DateTime date) {
    return _monthYear.format(date);
  }

  static String formatTime(DateTime date) {
    return _time.format(date);
  }

  static String formatDateTime(DateTime date) {
    return _dateTime.format(date);
  }

  static String formatIsoDate(DateTime date) {
    return _isoDate.format(date);
  }

  static String formatNumber(int number) {
    return _number.format(number);
  }

  static String formatCurrency(int amount) {
    return _currency.format(amount);
  }

  static String formatPercent(double value) {
    return _percent.format(value);
  }

  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month) {
      return '${start.day} - ${formatFullDate(end)}';
    }
    return '${formatShortDate(start)} - ${formatShortDate(end)}';
  }

  static String formatRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return formatShortDate(date);
    } else if (difference.inDays > 0) {
      return '${difference.inDays} hari yang lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit yang lalu';
    } else {
      return 'Baru saja';
    }
  }

  static String formatPages(int fromPage, int toPage) {
    return 'Hal. $fromPage - $toPage';
  }

  static String formatPageCount(int count) {
    return '$count halaman';
  }

  static String formatJuz(int juz) {
    return 'Juz $juz';
  }

  static String formatNIM(String nim) {
    if (nim.length <= 4) return nim;
    return nim;
  }

  static String formatPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleaned.length <= 4) return cleaned;
    if (cleaned.length <= 8) {
      return '${cleaned.substring(0, 4)}-${cleaned.substring(4)}';
    }
    return '${cleaned.substring(0, 4)}-${cleaned.substring(4, 8)}-${cleaned.substring(8)}';
  }

  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
