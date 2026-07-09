import 'package:yuk_ngaji/core/constants/app_constants.dart';
import 'package:yuk_ngaji/core/constants/app_strings.dart';

class Validators {
  Validators._();

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (!RegexPatterns.email.hasMatch(value)) {
      return AppStrings.emailInvalid;
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (value.length < 8) {
      return AppStrings.passwordTooShort;
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (value != password) {
      return AppStrings.passwordNotMatch;
    }
    return null;
  }

  static String? validateRequired(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return fieldName != null ? '$fieldName wajib diisi' : AppStrings.fieldRequired;
    }
    return null;
  }

  static String? validateNIM(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (!RegexPatterns.nim.hasMatch(value)) {
      return AppStrings.nimInvalid;
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    if (!RegexPatterns.phone.hasMatch(value)) {
      return AppStrings.phoneInvalid;
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (value.length < 2) {
      return 'Nama minimal 2 karakter';
    }
    if (value.length > 50) {
      return 'Nama maksimal 50 karakter';
    }
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (!RegExp(r'^[0-9]{10,13}$').hasMatch(cleaned)) {
      return AppStrings.phoneInvalid;
    }
    return null;
  }

  static String? validatePageRange(String? fromPage, String? toPage) {
    if (fromPage == null || fromPage.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (toPage == null || toPage.isEmpty) {
      return AppStrings.fieldRequired;
    }

    final from = int.tryParse(fromPage);
    final to = int.tryParse(toPage);

    if (from == null || to == null) {
      return 'Harus berupa angka';
    }

    if (from < 1 || from > AppConstants.totalPages) {
      return 'Halaman harus antara 1 - ${AppConstants.totalPages}';
    }

    if (to < 1 || to > AppConstants.totalPages) {
      return 'Halaman harus antara 1 - ${AppConstants.totalPages}';
    }

    if (to < from) {
      return 'Halaman akhir harus lebih besar dari halaman awal';
    }

    return null;
  }

  static String? validateJuzNumber(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    final juz = int.tryParse(value);
    if (juz == null) {
      return 'Harus berupa angka';
    }

    if (juz < 1 || juz > AppConstants.totalJuz) {
      return 'Juz harus antara 1 - ${AppConstants.totalJuz}';
    }

    return null;
  }

  static String? validateDate(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    return null;
  }

  static String? validateEndDate(String? value, DateTime? startDate) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }

    if (startDate != null) {
      final endDate = DateTime.tryParse(value);
      if (endDate != null && endDate.isBefore(startDate)) {
        return 'Tanggal selesai harus setelah tanggal mulai';
      }
    }

    return null;
  }

  static String? validateTitle(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (value.length < 3) {
      return 'Judul minimal 3 karakter';
    }
    if (value.length > 100) {
      return 'Judul maksimal 100 karakter';
    }
    return null;
  }

  static String? validateContent(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    if (value.length < 10) {
      return 'Konten minimal 10 karakter';
    }
    return null;
  }
}
