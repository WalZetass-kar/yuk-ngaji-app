import 'package:flutter/material.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';
import 'package:yuk_ngaji/core/utils/helpers.dart';

class AppBadge extends StatelessWidget {
  final String text;
  final Color? color;
  final Color? textColor;
  final bool isSmall;
  final bool showIcon;
  final IconData? icon;

  const AppBadge({
    super.key,
    required this.text,
    this.color,
    this.textColor,
    this.isSmall = false,
    this.showIcon = false,
    this.icon,
  });

  factory AppBadge.status(String status, {bool isSmall = false}) {
    return AppBadge(
      text: Helpers.getStatusText(status),
      color: Helpers.getStatusColor(status),
      isSmall: isSmall,
      showIcon: true,
      icon: Helpers.getStatusIcon(status),
    );
  }

  factory AppBadge.role(String role, {bool isSmall = false}) {
    return AppBadge(
      text: Helpers.getRoleText(role),
      color: _getRoleColor(role),
      isSmall: isSmall,
    );
  }

  static Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'super_admin':
        return AppColors.danger;
      case 'admin':
        return AppColors.warning;
      case 'user':
      default:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.primary;
    final effectiveTextColor = textColor ?? AppColors.textOnPrimary;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 6 : 10,
        vertical: isSmall ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: effectiveColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(
          isSmall ? 4 : AppConstants.smallBorderRadius,
        ),
        border: Border.all(
          color: effectiveColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon && icon != null) ...[
            Icon(
              icon,
              size: isSmall ? 12 : 14,
              color: effectiveColor,
            ),
            SizedBox(width: isSmall ? 2 : 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: isSmall ? 10 : 12,
              fontWeight: FontWeight.w600,
              color: effectiveColor,
            ),
          ),
        ],
      ),
    );
  }
}

class AppNumberBadge extends StatelessWidget {
  final int number;
  final bool showZero;
  final Color? color;

  const AppNumberBadge({
    super.key,
    required this.number,
    this.showZero = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (number == 0 && !showZero) {
      return const SizedBox.shrink();
    }

    final effectiveColor = color ?? AppColors.danger;

    return Container(
      constraints: const BoxConstraints(
        minWidth: 20,
        minHeight: 20,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: effectiveColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          number > 99 ? '99+' : '$number',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppColors.textOnPrimary,
          ),
        ),
      ),
    );
  }
}
