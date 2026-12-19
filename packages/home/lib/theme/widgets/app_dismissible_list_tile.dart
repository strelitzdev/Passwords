import 'package:material_ui/material_ui.dart';

import 'app_list_tile.dart';

/// An [AppListTile] that can be dismissed with a swipe.
///
/// Give each tile a stable, unique [key] and remove it from the list in
/// [onDismissed]. Use [confirmDismiss] to approve a dismissal beforehand.
class AppDismissibleListTile extends StatelessWidget {
  const AppDismissibleListTile({
    required Key key,
    required this.title,
    required this.onDismissed,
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
    this.confirmDismiss,
    this.direction = DismissDirection.horizontal,
    this.background,
    this.secondaryBackground,
  }) : super(key: key);

  final String title;
  final String? subtitle;
  final List<Widget> details;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final int? titleMaxLines;
  final double subtitleSpacing;
  final EdgeInsetsGeometry? padding;

  final DismissDirectionCallback onDismissed;
  final ConfirmDismissCallback? confirmDismiss;
  final DismissDirection direction;
  final Widget? background;
  final Widget? secondaryBackground;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: const ValueKey('dismissible'),
      onDismissed: onDismissed,
      confirmDismiss: confirmDismiss,
      direction: direction,
      background: background,
      secondaryBackground: secondaryBackground,
      child: AppListTile(
        title: title,
        subtitle: subtitle,
        details: details,
        leading: leading,
        trailing: trailing,
        onTap: onTap,
        onLongPress: onLongPress,
        selected: selected,
        titleMaxLines: titleMaxLines,
        subtitleSpacing: subtitleSpacing,
        padding: padding,
      ),
    );
  }
}
