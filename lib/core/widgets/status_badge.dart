import 'package:flutter/material.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';

enum StatusType { danger, warning, success, grey }

class StatusBadge extends StatelessWidget {
  final String label;
  final StatusType type;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();

    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontFamily: 'Poppins', 
          color: colors.$2,
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  (Color, Color) _getColors() {
    switch (type) {
      case StatusType.danger:
        return (AppColors.dangerLight, AppColors.danger);
      case StatusType.warning:
        return (AppColors.warningLight, AppColors.warning);
      case StatusType.success:
        return (AppColors.successLight, AppColors.success);
      case StatusType.grey:
        return (const Color(0xFFEEEEEE), const Color(0xFF757575));
    }
  }
}
