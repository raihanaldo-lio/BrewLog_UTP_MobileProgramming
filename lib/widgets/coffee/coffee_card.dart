import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/brew_colors.dart';
import '../../models/coffee.dart';
import '../common/coffee_image.dart';
import '../common/favorite_button.dart';

/// Vertical product-style card: photo, favorite toggle, name, short info.
/// Desktop gets a gentle zoom on hover.
class CoffeeCard extends StatefulWidget {
  const CoffeeCard({super.key, required this.coffee});

  final Coffee coffee;

  /// Height needed below the image for text, used by grids with a fixed tile height.
  static const double textBlockHeight = 128;

  @override
  State<CoffeeCard> createState() => _CoffeeCardState();
}

class _CoffeeCardState extends State<CoffeeCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final coffee = widget.coffee;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        button: true,
        label: 'Open ${coffee.title}',
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: () =>
              context.push('/coffee/${Uri.encodeComponent(coffee.id)}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 4 / 5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: AnimatedScale(
                        scale: _hovered ? 1.05 : 1,
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        child: CoffeeImage(url: coffee.imageUrl),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: FavoriteButton(coffee: coffee),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                coffee.category.label.toUpperCase(),
                style: context.tt.labelSmall?.copyWith(color: c.accentStrong),
              ),
              const SizedBox(height: 4),
              Text(
                coffee.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.tt.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                coffee.shortDescription,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.tt.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
