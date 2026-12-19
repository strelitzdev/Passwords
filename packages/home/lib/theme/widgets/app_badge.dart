import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';

enum AppBadgeTone { primary, secondary, neutral, error }

/// A small pill-shaped label, optionally with an icon.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.icon,
    this.tone = AppBadgeTone.primary,
  });

  final String label;
  final IconData? icon;
  final AppBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final (background, foreground) = switch (tone) {
      AppBadgeTone.primary => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      AppBadgeTone.secondary => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      AppBadgeTone.neutral => (
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
      AppBadgeTone.error => (colors.errorContainer, colors.onErrorContainer),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceSm,
        vertical: tokens.spaceXxs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            SizedBox(width: tokens.spaceXs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelMedium?.copyWith(
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
