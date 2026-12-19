import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

/// Helpers for common alert and confirmation dialogs.
abstract final class AppDialogs {
  /// Shows a confirmation dialog. Resolves to `true` only when confirmed.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    String? message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;

        return AlertDialog(
          title: Text(title),
          content: message == null ? null : Text(message),
          actions: [
            TextButton(
              onPressed: () => context.router.pop(false),
              child: Text(cancelLabel),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(
                      backgroundColor: colors.error,
                      foregroundColor: colors.onError,
                    )
                  : null,
              onPressed: () => context.router.pop(true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  /// Shows an informational dialog with a single dismiss action.
  static Future<void> alert(
    BuildContext context, {
    required String title,
    String? message,
    String dismissLabel = 'OK',
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: message == null ? null : Text(message),
        actions: [
          FilledButton(
            onPressed: () => context.router.pop(),
            child: Text(dismissLabel),
          ),
        ],
      ),
    );
  }
}
