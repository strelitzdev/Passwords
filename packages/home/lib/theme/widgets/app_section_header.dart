import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';

enum AppSectionHeaderStyle {
  /// Large page title using `headlineSmall`.
  page,

  /// Section title using `titleMedium`.
  section,
}

/// A title with an optional muted subtitle and trailing widget.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.style = AppSectionHeaderStyle.section,
    this.subtitleSpacing,
  });

  const AppSectionHeader.page({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.subtitleSpacing,
  }) : style = AppSectionHeaderStyle.page;

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final AppSectionHeaderStyle style;

  /// Gap between title and subtitle. Defaults to [AppTokens.spaceXs].
  final double? subtitleSpacing;

  @override
  Widget build(BuildContext context) {
    final textStyles = context.textStyles;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: style == AppSectionHeaderStyle.page
              ? textStyles.headlineSmall
              : textStyles.titleMedium,
        ),
        if (subtitle != null) ...[
          SizedBox(height: subtitleSpacing ?? context.tokens.spaceXs),
          Text(
            subtitle!,
            style: textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );

    if (trailing == null) return header;

    return Row(
      children: [
        Expanded(child: header),
        SizedBox(width: context.tokens.spaceSm),
        trailing!,
      ],
    );
  }
}
