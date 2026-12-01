import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/brew_colors.dart';

/// Pops the current route, or navigates to [fallback] when the page was opened
/// directly (e.g. after a browser refresh) and there is nothing to pop.
void goBackOr(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

/// Top bar for secondary pages: clear Back button + optional actions.
class BackBar extends StatelessWidget {
  const BackBar({
    super.key,
    required this.fallbackLocation,
    this.label = 'Back',
    this.actions = const [],
  });

  final String fallbackLocation;
  final String label;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: () => goBackOr(context, fallbackLocation),
            style: TextButton.styleFrom(foregroundColor: c.text),
            icon: const Icon(Icons.arrow_back, size: 20),
            label: Text(label),
          ),
          const Spacer(),
          ...actions,
        ],
      ),
    );
  }
}
