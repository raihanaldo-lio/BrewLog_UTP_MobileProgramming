import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/brew_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/coffee.dart';
import '../../providers/coffee_provider.dart';
import '../../providers/journal_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/coffee/coffee_card.dart';
import '../../widgets/common/brew_search_field.dart';
import '../../widgets/common/brew_footer.dart';
import '../../widgets/common/coffee_cup_art.dart';
import '../../widgets/common/coffee_image.dart';
import '../../widgets/common/content_frame.dart';
import '../../widgets/common/data_source_banner.dart';
import '../../widgets/common/favorite_button.dart';
import '../../widgets/common/profile_avatar.dart';
import '../../widgets/common/reveal.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/common/skeleton.dart';
import '../../widgets/journal/journal_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Sends the typed query to Explore, where the real search results live.
  void _submit(String text) {
    final coffee = context.read<CoffeeProvider>();
    coffee.setFilter(CoffeeProvider.allFilter);
    coffee.setQuery(text.trim());
    context.go('/explore');
  }

  @override
  Widget build(BuildContext context) {
    final desktop = Responsive.isDesktop(context);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: ContentFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Header(),
              SizedBox(height: desktop ? 8 : 12),
              _Hero(controller: _search, onSubmit: _submit),
              SizedBox(height: Responsive.sectionGap(context)),
              const DataSourceBanner(),
              const _FeaturedSection(),
              SizedBox(height: Responsive.sectionGap(context)),
              const _CollectionSection(),
              SizedBox(height: Responsive.sectionGap(context)),
              const _JournalPreview(),
              SizedBox(height: Responsive.sectionGap(context)),
              const BrewFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final avatar = context.select<ThemeProvider, Uint8List?>((p) => p.avatar);
    final name = context.select<ThemeProvider, String>((p) => p.profileName);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
          ),
          Text(
            'BREWLOG',
            style: context.tt.titleLarge?.copyWith(letterSpacing: 4),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Profile & settings',
            icon: avatar == null
                ? const Icon(Icons.person_outline)
                : ProfileAvatar(radius: 15, bytes: avatar, name: name),
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.controller, required this.onSubmit});

  final TextEditingController controller;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final tt = context.tt;
    final desktop = Responsive.isDesktop(context);
    final tablet = Responsive.sizeOf(context) == ScreenSize.tablet;

    final headline = Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Find your '),
          TextSpan(
            text: 'perfect cup.',
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: c.accentStrong,
            ),
          ),
        ],
      ),
      style: desktop
          ? tt.displayLarge?.copyWith(fontSize: 60)
          : tt.displayLarge,
    );

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('Coffee, discovered & noted'),
        const SizedBox(height: 16),
        Reveal(child: headline),
        const SizedBox(height: 16),
        Reveal(
          delay: const Duration(milliseconds: 120),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              'Browse classic coffee drinks, save the ones you love, and keep a '
              'personal diary of every cup you taste.',
              style: tt.bodyLarge?.copyWith(color: c.textMuted),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Reveal(
          delay: const Duration(milliseconds: 220),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: BrewSearchField(
              controller: controller,
              onChanged: (_) {},
              onSubmitted: onSubmit,
            ),
          ),
        ),
      ],
    );

    final art = Reveal(
      delay: const Duration(milliseconds: 150),
      duration: const Duration(milliseconds: 900),
      startScale: 0.9,
      child: CoffeeCupArt(size: desktop ? 330 : (tablet ? 280 : 210)),
    );

    if (desktop || tablet) {
      return Padding(
        padding: EdgeInsets.only(top: desktop ? 8 : 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(flex: 6, child: text),
            const SizedBox(width: 40),
            Expanded(flex: 4, child: Center(child: art)),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        text,
        const SizedBox(height: 36),
        Center(child: art),
      ],
    );
  }
}

class _FeaturedSection extends StatelessWidget {
  const _FeaturedSection();

  @override
  Widget build(BuildContext context) {
    final coffeeProvider = context.watch<CoffeeProvider>();
    final desktop = !Responsive.isMobile(context);

    if (coffeeProvider.isLoading) {
      return desktop
          ? const Row(
              children: [
                Expanded(flex: 6, child: SkeletonBox(height: 360)),
                SizedBox(width: 40),
                Expanded(flex: 5, child: SkeletonBox(height: 200)),
              ],
            )
          : const SkeletonBox(height: 320);
    }

    final coffee = coffeeProvider.featured;
    if (coffee == null) return const SizedBox.shrink();

    final image = AspectRatio(
      aspectRatio: desktop ? 16 / 10 : 4 / 3.4,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: CoffeeImage(url: coffee.imageUrl, iconSize: 64),
          ),
          Positioned(top: 12, right: 12, child: FavoriteButton(coffee: coffee)),
        ],
      ),
    );

    final info = _FeaturedInfo(coffee: coffee);

    return Reveal(
      child: desktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: image),
                const SizedBox(width: 48),
                Expanded(flex: 5, child: info),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [image, const SizedBox(height: 20), info],
            ),
    );
  }
}

class _FeaturedInfo extends StatelessWidget {
  const _FeaturedInfo({required this.coffee});

  final Coffee coffee;

  @override
  Widget build(BuildContext context) {
    final tt = context.tt;
    final c = context.brew;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow('Featured · ${coffee.category.label}'),
        const SizedBox(height: 10),
        Text(coffee.title, style: tt.displayMedium),
        const SizedBox(height: 12),
        Text(
          coffee.description,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: tt.bodyLarge?.copyWith(color: c.textMuted),
        ),
        if (coffee.ingredients.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            coffee.ingredientsLine,
            style: tt.labelMedium?.copyWith(color: c.accentStrong),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () =>
              context.push('/coffee/${Uri.encodeComponent(coffee.id)}'),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward, size: 18),
          label: const Text('View details'),
        ),
      ],
    );
  }
}

class _CollectionSection extends StatelessWidget {
  const _CollectionSection();

  @override
  Widget build(BuildContext context) {
    final coffeeProvider = context.watch<CoffeeProvider>();
    final width = MediaQuery.sizeOf(context).width;
    final desktop = Responsive.isDesktop(context);

    Widget body;
    if (coffeeProvider.isLoading) {
      body = Row(
        children: List.generate(
          desktop ? 4 : 2,
          (_) => const Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: 20),
              child: SkeletonBox(height: 320),
            ),
          ),
        ),
      );
    } else if (coffeeProvider.all.isEmpty) {
      body = const SizedBox.shrink();
    } else if (desktop) {
      final items = coffeeProvider.all.take(4).toList();
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 20),
            Expanded(child: CoffeeCard(coffee: items[i])),
          ],
        ],
      );
    } else {
      final cardWidth = width < 420 ? 190.0 : 220.0;
      final items = coffeeProvider.all.take(10).toList();
      body = SizedBox(
        height: cardWidth * 1.25 + CoffeeCard.textBlockHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (_, i) => SizedBox(
            width: cardWidth,
            child: CoffeeCard(coffee: items[i]),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          eyebrow: 'The collection',
          title: 'Brews worth trying',
          actionLabel: 'View all',
          onAction: () {
            context.read<CoffeeProvider>().clearFilters();
            context.go('/explore');
          },
        ),
        const SizedBox(height: 24),
        body,
      ],
    );
  }
}

class _JournalPreview extends StatelessWidget {
  const _JournalPreview();

  @override
  Widget build(BuildContext context) {
    final journal = context.watch<JournalProvider>();
    final c = context.brew;
    final recent = journal.entries.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          eyebrow: 'My coffee journal',
          title: 'Every cup has a story',
          actionLabel: 'Open journal',
          onAction: () => context.go('/journal'),
        ),
        const SizedBox(height: 24),
        if (recent.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your journal is empty', style: context.tt.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Write down your first cup - what it was, how it tasted, how much you liked it.',
                  style: context.tt.bodyMedium?.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => context.push('/journal/new'),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add your first entry'),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < recent.length; i++) ...[
                      if (i > 0) const SizedBox(width: 16),
                      Expanded(
                        child: JournalEntryCard(
                          entry: recent[i],
                          compact: true,
                        ),
                      ),
                    ],
                  ],
                );
              }
              return Column(
                children: [
                  for (final entry in recent) ...[
                    JournalEntryCard(entry: entry, compact: true),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
      ],
    );
  }
}
