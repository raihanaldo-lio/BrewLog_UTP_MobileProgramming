import 'package:flutter/material.dart';

import '../theme/brew_colors.dart';
import 'responsive.dart';

/// Root messenger so feedback can survive route changes (e.g. "saved" shown
/// after the form screen has already been popped).
final GlobalKey<ScaffoldMessengerState> rootMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void showBrewSnack(String message, {bool isError = false}) {
  final messenger = rootMessengerKey.currentState;
  if (messenger == null) return;
  final context = messenger.context;
  final colors = Theme.of(context).extension<BrewColors>();
  final wide = !Responsive.isMobile(context);

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        width: wide ? 420 : null,
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              size: 20,
              color: colors?.canvas,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}
