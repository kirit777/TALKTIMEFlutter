import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:talktime/core/constants/app_constants.dart';

class AccessibleActionButton extends StatelessWidget {
  const AccessibleActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isPrimary = false,
    this.enableHaptics = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isPrimary;
  final bool enableHaptics;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    void handleTap() {
      if (onPressed == null) return;
      if (enableHaptics) {
        HapticFeedback.selectionClick();
      }
      onPressed!();
    }

    final Widget labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    if (isPrimary) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, AppConstants.minTouchTarget),
            shape: const StadiumBorder(),
          ),
          onPressed: onPressed == null ? null : handleTap,
          icon: icon != null ? Icon(icon, size: 20) : const SizedBox.shrink(),
          label: labelWidget,
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, AppConstants.minTouchTarget),
          backgroundColor: colorScheme.surfaceContainerHighest,
          side: BorderSide(color: colorScheme.outline, width: 1.2),
          shape: const StadiumBorder(),
        ),
        onPressed: onPressed == null ? null : handleTap,
        icon: icon != null
            ? Icon(icon, size: 20, color: colorScheme.primary)
            : const SizedBox.shrink(),
        label: labelWidget,
      ),
    );
  }
}