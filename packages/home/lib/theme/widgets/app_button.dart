import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';

enum AppButtonVariant { filled, tonal, outlined, text }

enum AppButtonSize {
  /// Standard Material button sizing and shape.
  regular,

  /// Full-width, [AppTokens.controlHeight] tall, rounded with [AppTokens.radiusLg].
  large,
}

/// A button supporting multiple variants, an optional icon and a loading state.
///
/// While [loading] is true the button is disabled and shows a spinner.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.size = AppButtonSize.regular,
    this.icon,
    this.loading = false,
  });

  const AppButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.loading = false,
  }) : variant = AppButtonVariant.filled;

  const AppButton.tonal({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.loading = false,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.loading = false,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.loading = false,
  }) : variant = AppButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool loading;

  ButtonStyle? _style(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    final tonal = variant == AppButtonVariant.tonal
        ? FilledButton.styleFrom(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
          )
        : null;

    if (size == AppButtonSize.regular) return tonal;

    final large = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size.fromHeight(tokens.controlHeight),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusLg),
        ),
      ),
    );

    return tonal?.merge(large) ?? large;
  }

  @override
  Widget build(BuildContext context) {
    final style = _style(context);
    final callback = loading ? null : onPressed;
    final text = Text(label);
    final Widget? leading = loading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : icon != null
        ? Icon(icon)
        : null;

    switch (variant) {
      case AppButtonVariant.filled:
      case AppButtonVariant.tonal:
        return leading == null
            ? FilledButton(onPressed: callback, style: style, child: text)
            : FilledButton.icon(
                onPressed: callback,
                style: style,
                icon: leading,
                label: text,
              );
      case AppButtonVariant.outlined:
        return leading == null
            ? OutlinedButton(onPressed: callback, style: style, child: text)
            : OutlinedButton.icon(
                onPressed: callback,
                style: style,
                icon: leading,
                label: text,
              );
      case AppButtonVariant.text:
        return leading == null
            ? TextButton(onPressed: callback, style: style, child: text)
            : TextButton.icon(
                onPressed: callback,
                style: style,
                icon: leading,
                label: text,
              );
    }
  }
}
