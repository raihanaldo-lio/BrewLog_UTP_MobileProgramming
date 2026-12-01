import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../constants.dart';

enum ScreenSize { mobile, tablet, desktop }

class Responsive {
  const Responsive._();

  static ScreenSize sizeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < Breakpoints.mobile) return ScreenSize.mobile;
    if (width < Breakpoints.tablet) return ScreenSize.tablet;
    return ScreenSize.desktop;
  }

  static bool isMobile(BuildContext context) =>
      sizeOf(context) == ScreenSize.mobile;

  static bool isDesktop(BuildContext context) =>
      sizeOf(context) == ScreenSize.desktop;

  /// Horizontal page padding for the current screen size.
  static double padding(BuildContext context) {
    switch (sizeOf(context)) {
      case ScreenSize.mobile:
        return 20;
      case ScreenSize.tablet:
        return 32;
      case ScreenSize.desktop:
        return 48;
    }
  }

  /// Space above the first element of every page, so all pages start at the
  /// same height.
  static double pageTop(BuildContext context) {
    switch (sizeOf(context)) {
      case ScreenSize.mobile:
        return 24;
      case ScreenSize.tablet:
        return 36;
      case ScreenSize.desktop:
        return 48;
    }
  }

  /// Vertical gap between big page sections.
  static double sectionGap(BuildContext context) =>
      isDesktop(context) ? 64 : 48;

  /// Total horizontal inset to apply to a full-width sliver so it lines up
  /// with [ContentFrame] content (which is centered, max [Breakpoints.maxContent]).
  static double gutter(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = padding(context);
    return math.max(pad, (width - Breakpoints.maxContent) / 2 + pad);
  }

  /// Number of grid columns for a given available width.
  static int gridColumns(double availableWidth) {
    if (availableWidth < 640) return 2;
    if (availableWidth < 900) return 3;
    return 4;
  }
}
