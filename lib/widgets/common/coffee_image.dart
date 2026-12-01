import 'package:flutter/material.dart';

import '../../core/theme/brew_colors.dart';
import 'coffee_cup_art.dart';
import 'skeleton.dart';

/// Network image with a loading skeleton and a graceful placeholder when the
/// URL is missing or broken (some public API images are dead links).
class CoffeeImage extends StatelessWidget {
  const CoffeeImage({
    super.key,
    required this.url,
    this.iconSize = 44,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final double iconSize;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final address = url;
    if (address == null) return _Placeholder(iconSize: iconSize);

    return Image.network(
      address,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      // If the image host does not send CORS headers, fall back to a plain
      // <img> element on Flutter Web instead of showing nothing.
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const SkeletonBox(radius: 0);
      },
      errorBuilder: (context, error, stack) => _Placeholder(iconSize: iconSize),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.iconSize});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return ColoredBox(
      color: c.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shortest = constraints.biggest.shortestSide;
          final size = shortest.isFinite
              ? (shortest * 0.62).clamp(48.0, 220.0)
              : iconSize * 2;
          return Center(child: CoffeeCupArt(size: size));
        },
      ),
    );
  }
}
