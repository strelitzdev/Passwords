import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';

/// A themed card with optional tap handling and a selected outline.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding,
    this.selected = false,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Defaults to [AppTokens.spaceXl] on all sides.
  final EdgeInsetsGeometry? padding;

  /// Draws a 2px primary-colored outline when true.
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final content = Padding(
      padding: padding ?? EdgeInsets.all(tokens.spaceXl),
      child: child,
    );

    return Card(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusXl),
        side: selected
            ? BorderSide(color: context.colors.primary, width: 2)
            : BorderSide.none,
      ),
      child: onTap == null && onLongPress == null
          ? content
          : InkWell(onTap: onTap, onLongPress: onLongPress, child: content),
    );
  }
}
