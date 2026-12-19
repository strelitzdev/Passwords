import 'package:material_ui/material_ui.dart';

import '../app_tokens.dart';

enum AppSnackbarTone { info, success, error }

/// Helpers for showing consistently styled, floating snackbars.
abstract final class AppSnackbar {
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context,
    String message, {
    AppSnackbarTone tone = AppSnackbarTone.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
  }) {
    final colors = context.colors;
    final (background, foreground, icon) = switch (tone) {
      AppSnackbarTone.info => (
        colors.inverseSurface,
        colors.onInverseSurface,
        Icons.info_outline,
      ),
      AppSnackbarTone.success => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
        Icons.check_circle_outline,
      ),
      AppSnackbarTone.error => (
        colors.errorContainer,
        colors.onErrorContainer,
        Icons.error_outline,
      ),
    };

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();

    return messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: background,
        duration: duration,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.tokens.radiusMd),
        ),
        content: Row(
          children: [
            Icon(icon, color: foreground),
            SizedBox(width: context.tokens.spaceMd),
            Expanded(
              child: Text(message, style: TextStyle(color: foreground)),
            ),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: foreground,
                onPressed: onAction ?? () {},
              ),
      ),
    );
  }

  static void success(BuildContext context, String message) =>
      show(context, message, tone: AppSnackbarTone.success);

  static void error(BuildContext context, String message) =>
      show(context, message, tone: AppSnackbarTone.error);
}
