import 'package:flutter/material.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/constants/app_constants.dart';

enum ButtonVariant { primary, secondary, outline, text, danger }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool isLoading;
  final bool isDestructive;
  final IconData? icon;
  final double? width;
  final double? height;
  final EdgeInsets? padding;
  final bool isExpanded;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.isDestructive = false,
    this.icon,
    this.width,
    this.height,
    this.padding,
    this.isExpanded = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveVariant = isDestructive ? ButtonVariant.danger : variant;

    if (effectiveVariant == ButtonVariant.text) {
      return _buildTextButton();
    }

    if (effectiveVariant == ButtonVariant.outline) {
      return _buildOutlinedButton();
    }

    return _buildElevatedButton(effectiveVariant);
  }

  Widget _buildElevatedButton(ButtonVariant variant) {
    Color backgroundColor;
    Color foregroundColor;

    switch (variant) {
      case ButtonVariant.secondary:
        backgroundColor = AppColors.secondary;
        foregroundColor = AppColors.textOnPrimary;
        break;
      case ButtonVariant.danger:
        backgroundColor = AppColors.danger;
        foregroundColor = AppColors.textOnPrimary;
        break;
      default:
        backgroundColor = AppColors.primary;
        foregroundColor = AppColors.textOnPrimary;
    }

    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        disabledBackgroundColor: backgroundColor.withValues(alpha: 0.6),
        minimumSize: Size(
          width ?? 0,
          height ?? AppConstants.defaultButtonHeight,
        ),
        padding: padding ??
            const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
              vertical: AppConstants.smallPadding,
            ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        ),
        elevation: 2,
      ),
      child: _buildChild(foregroundColor),
    );

    if (isExpanded) {
      return SizedBox(
        width: double.infinity,
        child: button,
      );
    }

    return button;
  }

  Widget _buildOutlinedButton() {
    final color = isDestructive ? AppColors.danger : AppColors.primary;

    final button = OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(
          color: isLoading ? color.withValues(alpha: 0.6) : color,
          width: 1.5,
        ),
        minimumSize: Size(
          width ?? 0,
          height ?? AppConstants.defaultButtonHeight,
        ),
        padding: padding ??
            const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
              vertical: AppConstants.smallPadding,
            ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        ),
      ),
      child: _buildChild(color),
    );

    if (isExpanded) {
      return SizedBox(
        width: double.infinity,
        child: button,
      );
    }

    return button;
  }

  Widget _buildTextButton() {
    final color = isDestructive ? AppColors.danger : AppColors.primary;

    final button = TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        minimumSize: Size(
          width ?? 0,
          height ?? AppConstants.defaultButtonHeight,
        ),
        padding: padding ??
            const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
              vertical: AppConstants.smallPadding,
            ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        ),
      ),
      child: _buildChild(color),
    );

    if (isExpanded) {
      return SizedBox(
        width: double.infinity,
        child: button,
      );
    }

    return button;
  }

  Widget _buildChild(Color color) {
    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(text),
        ],
      );
    }

    return Text(text);
  }
}
