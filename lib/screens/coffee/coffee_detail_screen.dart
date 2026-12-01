import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/brew_colors.dart';
import '../../core/utils/responsive.dart';
import '../../data/flavor_catalog.dart';
import '../../models/coffee.dart';
import '../../providers/coffee_provider.dart';
import '../../widgets/coffee/coffee_card.dart';
import '../../widgets/common/back_bar.dart';
import '../../widgets/common/brew_pill.dart';
import '../../widgets/common/coffee_image.dart';
import '../../widgets/common/content_frame.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/favorite_button.dart';
import '../../widgets/common/reveal.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/common/skeleton.dart';

class CoffeeDetailScreen extends StatelessWidget {
  const CoffeeDetailScreen({super.key, required this.coffeeId});

  final String coffeeId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CoffeeProvider>();
    final coffee = provider.byId(coffeeId);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContentFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BackBar(
                  fallbackLocation: '/explore',
                  actions: [if (coffee != null) FavoriteButton(coffee: coffee)],
                ),
                if (coffee != null)
                  _Body(coffee: coffee)
                else if (provider.isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: SkeletonBox(height: 420),
                  )
                else
                  EmptyState(
                    icon: Icons.search_off,
                    title: 'Coffee not found',
                    message: 'We could not find this coffee. It may have been removed from the catalog.',
                    actionLabel: 'Browse the catalog',
                    onAction: () => context.go('/explore'),
                  ),
                const SizedBox(height: 56),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.coffee});

  final Coffee coffee;

  @override
  Widget build(BuildContext context) {
    final split = !Responsive.isMobile(context);
    final image = Reveal(
      startScale: 0.96,
      duration: const Duration(milliseconds: 800),
      child: AspectRatio(
        aspectRatio: split ? 4 / 5 : 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: CoffeeImage(url: coffee.imageUrl, iconSize: 72),
        ),
      ),
    );

    final info = Reveal(
      delay: const Duration(milliseconds: 120),
      child: _Info(coffee: coffee),
    );

    final related = context.watch<CoffeeProvider>().related(coffee);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (split)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: image),
              const SizedBox(width: 56),
              Expanded(flex: 6, child: info),
            ],
          )
        else ...[
          image,
          const SizedBox(height: 24),
          info,
        ],
        if (related.isNotEmpty) ...[
          const SizedBox(height: 64),
          const SectionHeader(
            eyebrow: 'You might also like',
            title: 'Related coffee',
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = Responsive.gridColumns(constraints.maxWidth);
              final shown = related.take(columns).toList();
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < columns; i++) ...[
                    if (i > 0) const SizedBox(width: 20),
                    Expanded(
                      child: i < shown.length
                          ? CoffeeCard(coffee: shown[i])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.coffee});

  final Coffee coffee;

  @override
  Widget build(BuildContext context) {
    final tt = context.tt;
    final c = context.brew;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(coffee.category.label),
        const SizedBox(height: 10),
        Text(coffee.title, style: tt.displayMedium),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final label in coffee.labels) BrewTag(label)],
        ),
        const SizedBox(height: 20),
        Text(
          coffee.description,
          style: tt.bodyLarge?.copyWith(color: c.textMuted),
        ),
        if (coffee.ingredients.isNotEmpty) ...[
          const SizedBox(height: 32),
          Text('Ingredients', style: tt.headlineSmall),
          const SizedBox(height: 12),
          for (final ingredient in coffee.ingredients)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: c.border)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(right: 14),
                    decoration: BoxDecoration(
                      color: c.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(child: Text(ingredient, style: tt.bodyLarge)),
                ],
              ),
            ),
        ],
        const SizedBox(height: 32),
        _FlavorSection(profile: coffee.flavor),
        const SizedBox(height: 28),
        OutlinedButton.icon(
          onPressed: () => context.push(
            '/journal/new?coffee=${Uri.encodeQueryComponent(coffee.title)}',
          ),
          icon: const Icon(Icons.edit_note, size: 22),
          label: const Text('Log this coffee in my journal'),
        ),
      ],
    );
  }
}

class _FlavorSection extends StatelessWidget {
  const _FlavorSection({required this.profile});

  final FlavorProfile profile;

  @override
  Widget build(BuildContext context) {
    final tt = context.tt;
    final c = context.brew;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Flavor profile', style: tt.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Curated by BREWLOG - this is not part of the public API data.',
          style: tt.bodySmall,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final note in profile.notes) BrewTag(note)],
        ),
        const SizedBox(height: 20),
        _Meter(label: 'Body', value: profile.body, color: c.accent),
        _Meter(label: 'Sweetness', value: profile.sweetness, color: c.accent),
        _Meter(label: 'Bitterness', value: profile.bitterness, color: c.accent),
        _Meter(label: 'Acidity', value: profile.acidity, color: c.accent),
      ],
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter({required this.label, required this.value, required this.color});

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 96, child: Text(label, style: context.tt.bodyMedium)),
          Expanded(
            child: Semantics(
              label: '$label ${(value * 100).round()} percent',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: value),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 6,
                    color: color,
                    backgroundColor: c.surfaceAlt,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
