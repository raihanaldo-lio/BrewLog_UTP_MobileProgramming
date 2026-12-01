import 'package:flutter/material.dart';

import '../../core/theme/brew_colors.dart';
import '../../core/utils/responsive.dart';
import 'section_header.dart';

/// Eyebrow + big serif title + optional subtitle. Every primary page starts
/// with this, at the same distance from the top.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.subtitleItalic = false,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final bool subtitleItalic;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final tt = context.tt;
    return Padding(
      padding: EdgeInsets.only(top: Responsive.pageTop(context), bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(eyebrow),
          const SizedBox(height: 8),
          Text(title, style: tt.displayMedium),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: subtitleItalic
                  ? tt.titleLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: c.accentStrong,
                    )
                  : tt.bodyMedium?.copyWith(color: c.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}
