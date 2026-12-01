import 'package:flutter/material.dart';

import '../../core/utils/responsive.dart';
import '../../models/coffee.dart';
import '../common/reveal.dart';
import '../common/skeleton.dart';
import 'coffee_card.dart';

/// Responsive sliver grid of [CoffeeCard]s. Column count adapts to width
/// (2 on phones, 3 on tablets, 4 on desktop) rather than just stretching.
class CoffeeSliverGrid extends StatelessWidget {
  const CoffeeSliverGrid({super.key, required this.coffees});

  final List<Coffee> coffees;

  static const double _crossSpacing = 20;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final columns = Responsive.gridColumns(width);
        final tileWidth = (width - _crossSpacing * (columns - 1)) / columns;

        return SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 28,
            crossAxisSpacing: _crossSpacing,
            mainAxisExtent: tileWidth * 1.25 + CoffeeCard.textBlockHeight,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final coffee = coffees[index];
            return Reveal(
              key: ValueKey(coffee.id),
              delay: Duration(milliseconds: 40 * (index % 8)),
              child: CoffeeCard(coffee: coffee),
            );
          }, childCount: coffees.length),
        );
      },
    );
  }
}

/// Placeholder grid shown while the API is loading.
class CoffeeGridSkeleton extends StatelessWidget {
  const CoffeeGridSkeleton({super.key, this.count = 8});

  final int count;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = Responsive.gridColumns(constraints.maxWidth);
        final tileWidth = (constraints.maxWidth - 20 * (columns - 1)) / columns;
        return Wrap(
          spacing: 20,
          runSpacing: 28,
          children: List.generate(count, (_) {
            return SizedBox(
              width: tileWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: tileWidth, height: tileWidth * 1.25),
                  const SizedBox(height: 14),
                  SkeletonBox(width: tileWidth * 0.4, height: 10),
                  const SizedBox(height: 8),
                  SkeletonBox(width: tileWidth * 0.75, height: 16),
                  const SizedBox(height: 8),
                  SkeletonBox(width: tileWidth * 0.9, height: 10),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}
