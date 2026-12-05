import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:talktime/core/theme/app_spacing.dart';

class AccessibleActionButton extends StatelessWidget {
  const AccessibleActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
    this.semanticHint,
    this.isPrimary = true,
    this.enableHaptics = true,
    this.expandWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? semanticLabel;
  final String? semanticHint;
  final bool isPrimary;
  final bool enableHaptics;
  final bool expandWidth;

  void _handlePress() {
    if (onPressed == null) return;
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
    onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final Widget buttonChild = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 22),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    final Widget button = isPrimary
        ? ElevatedButton(
            onPressed: onPressed == null ? null : _handlePress,
            child: buttonChild,
          )
        : OutlinedButton(
            onPressed: onPressed == null ? null : _handlePress,
            child: buttonChild,
          );

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: semanticLabel ?? label,
        hint: semanticHint,
        child: expandWidth
            ? SizedBox(width: double.infinity, child: button)
            : button,
      ),
    );
  }
}