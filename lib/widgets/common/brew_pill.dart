import 'package:flutter/material.dart';

import '../../core/theme/brew_colors.dart';

/// Selectable pill used for category filters and flavor tags.
class BrewPill extends StatelessWidget {
  const BrewPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dense = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(
              horizontal: dense ? 12 : 16,
              vertical: dense ? 7 : 10,
            ),
            decoration: BoxDecoration(
              color: selected ? c.text : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? c.text : c.border),
            ),
            child: Text(
              label,
              style: context.tt.labelMedium?.copyWith(
                color: selected ? c.canvas : c.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Non-interactive tag (flavor notes etc).
class BrewTag extends StatelessWidget {
  const BrewTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tint(c.accent, 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: context.tt.labelMedium?.copyWith(
          color: c.accentStrong,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
