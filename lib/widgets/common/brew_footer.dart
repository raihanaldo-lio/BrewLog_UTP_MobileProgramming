import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/theme/brew_colors.dart';

/// Quiet sign-off at the bottom of the Home page.
class BrewFooter extends StatelessWidget {
  const BrewFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Column(
        children: [
          Text(
            AppInfo.name,
            style: context.tt.titleLarge?.copyWith(letterSpacing: 4),
          ),
          const SizedBox(height: 6),
          Text(
            'Every cup has a story.',
            style: context.tt.bodySmall?.copyWith(fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
