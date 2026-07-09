import 'package:flutter/material.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get heading1 => TextStyle(fontFamily: 'Poppins', 
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  static TextStyle get heading2 => TextStyle(fontFamily: 'Poppins', 
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  static TextStyle get heading3 => TextStyle(fontFamily: 'Poppins', 
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get heading4 => TextStyle(fontFamily: 'Poppins', 
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get heading5 => TextStyle(fontFamily: 'Poppins', 
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get heading6 => TextStyle(fontFamily: 'Poppins', 
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get subtitle1 => TextStyle(fontFamily: 'Poppins', 
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      );

  static TextStyle get subtitle2 => TextStyle(fontFamily: 'Poppins', 
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
      );

  static TextStyle get bodyText1 => TextStyle(fontFamily: 'Poppins', 
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      );

  static TextStyle get bodyText2 => TextStyle(fontFamily: 'Poppins', 
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      );

  static TextStyle get caption => TextStyle(fontFamily: 'Poppins', 
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      );

  static TextStyle get overline => TextStyle(fontFamily: 'Poppins', 
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.5,
        color: AppColors.textSecondary,
      );

  static TextStyle get button => TextStyle(fontFamily: 'Poppins', 
        fontSize: 16,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get buttonSmall => TextStyle(fontFamily: 'Poppins', 
        fontSize: 14,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get link => TextStyle(fontFamily: 'Poppins', 
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.primary,
        decoration: TextDecoration.underline,
      );

  static TextStyle get hintText => TextStyle(fontFamily: 'Poppins', 
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textHint,
      );

  static TextStyle get labelText => TextStyle(fontFamily: 'Poppins', 
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      );

  static TextStyle get errorText => TextStyle(fontFamily: 'Poppins', 
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.danger,
      );

  static TextStyle get successText => TextStyle(fontFamily: 'Poppins', 
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.success,
      );

  static TextStyle get warningText => TextStyle(fontFamily: 'Poppins', 
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.warning,
      );

  static TextStyle get quranText => TextStyle(fontFamily: 'Poppins', 
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
        height: 2.0,
      );

  static TextStyle get arabicText => TextStyle(
        fontFamily: 'Poppins',
        fontSize: 28,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        height: 2.0,
      );

  static TextStyle get numberCircle => TextStyle(fontFamily: 'Poppins', 
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      );

  static TextStyle statValue({
    required Color color,
    double fontSize = 24,
  }) {
    return TextStyle(fontFamily: 'Poppins', 
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      color: color,
    );
  }

  static TextStyle statLabel({
    double fontSize = 12,
  }) {
    return TextStyle(fontFamily: 'Poppins', 
      fontSize: fontSize,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
    );
  }

  static TextStyle cardTitle({
    double fontSize = 16,
  }) {
    return TextStyle(fontFamily: 'Poppins', 
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );
  }

  static TextStyle cardSubtitle({
    double fontSize = 14,
  }) {
    return TextStyle(fontFamily: 'Poppins', 
      fontSize: fontSize,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
    );
  }

  static TextStyle chipLabel({
    double fontSize = 12,
  }) {
    return TextStyle(fontFamily: 'Poppins', 
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
    );
  }
}
