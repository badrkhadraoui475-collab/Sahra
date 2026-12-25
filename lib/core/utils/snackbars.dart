import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum SnackKind { info, success, error }

/// Clé du ScaffoldMessenger racine : permet d'afficher un message même
/// depuis un service ou après un changement d'écran.
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void showAppSnackBar(
  BuildContext? context,
  String message, {
  SnackKind kind = SnackKind.info,
  SnackBarAction? action,
}) {
  final messenger =
      (context != null ? ScaffoldMessenger.maybeOf(context) : null) ??
      rootScaffoldMessengerKey.currentState;
  if (messenger == null) return;

  final theme = context != null
      ? Theme.of(context)
      : Theme.of(rootScaffoldMessengerKey.currentContext!);
  final scheme = theme.colorScheme;
  final sahra = theme.extension<SahraColors>()!;

  final (background, foreground, icon) = switch (kind) {
    SnackKind.success => (
      sahra.success,
      scheme.brightness == Brightness.dark ? scheme.surface : Colors.white,
      Icons.check_circle_rounded,
    ),
    SnackKind.error => (
      scheme.errorContainer,
      scheme.onErrorContainer,
      Icons.error_rounded,
    ),
    SnackKind.info => (
      scheme.inverseSurface,
      scheme.onInverseSurface,
      Icons.info_rounded,
    ),
  };

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: background,
        duration: Duration(seconds: kind == SnackKind.error ? 5 : 3),
        action: action,
        content: Row(
          children: [
            Icon(icon, color: foreground, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
}
