import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/utils/responsive.dart';

/// Centers content with a comfortable max width and responsive side padding.
/// The child always fills the available width, so headings stay left-aligned
/// on every page (a shrink-wrapped child would be centered as a block).
class ContentFrame extends StatelessWidget {
  const ContentFrame({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.maxContent,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.padding(context),
          ),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}
