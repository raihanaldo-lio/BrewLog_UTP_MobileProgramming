import 'package:flutter/material.dart';

import '../../core/theme/brew_colors.dart';

/// 1-5 star rating. Read-only when [onChanged] is null.
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 18,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final interactive = onChanged != null;

    return Semantics(
      label: 'Rated $value out of 5',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          final filled = index < value;
          final star = Icon(
            filled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: filled ? c.accent : tint(c.textMuted, 0.6),
          );
          if (!interactive) return star;
          return Tooltip(
            message: '${index + 1} star${index == 0 ? '' : 's'}',
            child: InkResponse(
              radius: size,
              onTap: () => onChanged!(index + 1),
              child: Padding(padding: const EdgeInsets.all(4), child: star),
            ),
          );
        }),
      ),
    );
  }
}
