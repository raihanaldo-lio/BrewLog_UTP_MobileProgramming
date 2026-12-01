import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'brew_colors.dart';

/// One place that defines how every text field looks.
InputDecoration brewInput(
  BuildContext context, {
  String? label,
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? counterText,
}) {
  final c = context.brew;
  OutlineInputBorder border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTheme.radius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  final muted = context.tt.bodyMedium?.copyWith(color: c.textMuted);

  return InputDecoration(
    labelText: label,
    hintText: hint,
    counterText: counterText,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: c.surface,
    hintStyle: muted,
    labelStyle: muted,
    floatingLabelStyle: context.tt.labelMedium?.copyWith(color: c.accentStrong),
    errorStyle: context.tt.bodySmall?.copyWith(color: c.danger),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(c.border),
    enabledBorder: border(c.border),
    focusedBorder: border(c.accentStrong, 1.5),
    errorBorder: border(c.danger),
    focusedErrorBorder: border(c.danger, 1.5),
  );
}
