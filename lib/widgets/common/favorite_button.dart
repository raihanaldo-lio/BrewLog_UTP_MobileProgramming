import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/brew_colors.dart';
import '../../models/coffee.dart';
import '../../providers/favorites_provider.dart';

/// Heart toggle with a small "pop" animation. Reads/writes FavoritesProvider.
class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key, required this.coffee, this.size = 22});

  final Coffee coffee;
  final double size;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: 1.35,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 35,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.35,
        end: 1,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 65,
    ),
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    context.read<FavoritesProvider>().toggle(widget.coffee);
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final isFavorite = context.select<FavoritesProvider, bool>(
      (p) => p.isFavorite(widget.coffee.id),
    );
    final label = isFavorite ? 'Remove from favorites' : 'Add to favorites';

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: tint(c.surface, 0.92),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: ScaleTransition(
                scale: _scale,
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  size: widget.size,
                  color: isFavorite ? c.danger : c.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
