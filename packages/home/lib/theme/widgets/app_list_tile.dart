import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';
import 'app_card.dart';

/// A card-based list row with leading widget, title, subtitle, optional extra
/// [details] lines and a trailing widget.
///
/// When tappable and no [trailing] is given, a chevron is shown.
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.details = const [],
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.titleMaxLines = 1,
    this.subtitleSpacing = 0,
    this.padding,
  });

  final String title;
  final String? subtitle;

  /// Extra widgets shown below the subtitle.
  final List<Widget> details;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;

  /// Null allows unlimited lines.
  final int? titleMaxLines;
  final double subtitleSpacing;

  /// Defaults to [AppTokens.spaceMd] on all sides.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = context.colors;
    final textStyles = context.textStyles;
    final trailingWidget =
        trailing ??
        (onTap != null
            ? Icon(Icons.chevron_right, color: colors.onSurfaceVariant)
            : null);

    return AppCard(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      padding: padding ?? EdgeInsets.all(tokens.spaceMd),
      child: Row(
        children: [
          if (leading != null) ...[leading!, SizedBox(width: tokens.spaceLg)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: titleMaxLines,
                  overflow: TextOverflow.ellipsis,
                  style: textStyles.titleMedium,
                ),
                if (subtitle != null) ...[
                  if (subtitleSpacing > 0) SizedBox(height: subtitleSpacing),
                  Text(
                    subtitle!,
                    style: textStyles.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
                ...details,
              ],
            ),
          ),
          if (trailingWidget != null) ...[
            SizedBox(width: tokens.spaceLg),
            trailingWidget,
          ],
        ],
      ),
    );
  }
}
