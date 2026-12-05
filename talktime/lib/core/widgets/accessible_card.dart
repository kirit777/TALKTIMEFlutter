import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:talktime/core/theme/app_spacing.dart';

class AccessibleCard extends StatelessWidget {
  const AccessibleCard({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.semanticHint,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.enableHaptics = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final String? semanticHint;
  final EdgeInsetsGeometry padding;
  final bool enableHaptics;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BorderRadius borderRadius = BorderRadius.circular(
      AppSpacing.cardRadiusStandard,
    );

    final Widget content = Card(
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap == null
            ? null
            : () {
                if (enableHaptics) {
                  HapticFeedback.selectionClick();
                }
                onTap!();
              },
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );

    if (semanticLabel == null && onTap == null) {
      return content;
    }

    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        label: semanticLabel,
        hint: semanticHint,
        container: true,
        child: Focus(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
                width: 0.5,
              ),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}