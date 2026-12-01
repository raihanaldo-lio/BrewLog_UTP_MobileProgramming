import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/utils/responsive.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/coffee/coffee_grid.dart';
import '../../widgets/common/content_frame.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/page_header.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final items = favorites.items;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ContentFrame(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    eyebrow: 'Favorites',
                    title: 'Saved for later.',
                    subtitle: items.isEmpty
                        ? 'Coffees you love will live here.'
                        : (items.length == 1
                              ? '1 coffee you love'
                              : '${items.length} coffees you love'),
                  ),
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            SliverToBoxAdapter(
              child: ContentFrame(
                child: EmptyState(
                  showArt: true,
                  title: 'No favorites yet',
                  message: 'Tap the heart on any coffee to keep it here, even after you close the browser.',
                  actionLabel: 'Explore coffee',
                  onAction: () => context.go('/explore'),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.gutter(context),
              ),
              sliver: CoffeeSliverGrid(coffees: items),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 56)),
        ],
      ),
    );
  }
}
