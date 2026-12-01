import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/brew_colors.dart';
import '../../core/utils/responsive.dart';
import '../../providers/coffee_provider.dart';
import '../../widgets/coffee/coffee_grid.dart';
import '../../widgets/common/brew_pill.dart';
import '../../widgets/common/brew_search_field.dart';
import '../../widgets/common/content_frame.dart';
import '../../widgets/common/data_source_banner.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/page_header.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Keep the field in sync when the query was set elsewhere (Home search).
    final query = context.watch<CoffeeProvider>().query;
    if (_controller.text != query) {
      _controller.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final coffee = context.watch<CoffeeProvider>();
    final results = coffee.filtered;
    final gutter = Responsive.gutter(context);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ContentFrame(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PageHeader(
                    eyebrow: 'Explore',
                    title: 'The coffee catalog.',
                    subtitle: 'Search by name or ingredient, or narrow things down by style.',
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: BrewSearchField(
                      controller: _controller,
                      onChanged: context.read<CoffeeProvider>().setQuery,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final filter in coffee.filters)
                        BrewPill(
                          label: filter,
                          selected: coffee.filter == filter,
                          onTap: () =>
                              context.read<CoffeeProvider>().setFilter(filter),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const DataSourceBanner(),
                  if (!coffee.isLoading)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Text(
                        results.length == 1
                            ? '1 coffee'
                            : '${results.length} coffees',
                        style: context.tt.labelSmall,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (coffee.isLoading)
            SliverToBoxAdapter(
              child: ContentFrame(child: const CoffeeGridSkeleton()),
            )
          else if (results.isEmpty)
            SliverToBoxAdapter(
              child: ContentFrame(
                child: EmptyState(
                  icon: Icons.search_off,
                  title: 'No coffee found',
                  message: coffee.hasActiveFilters
                      ? 'Nothing matches your search and filters. Try a different word or clear the filters.'
                      : 'There is no coffee to show right now.',
                  actionLabel: coffee.hasActiveFilters
                      ? 'Clear filters'
                      : 'Try again',
                  onAction: () {
                    final provider = context.read<CoffeeProvider>();
                    if (provider.hasActiveFilters) {
                      provider.clearFilters();
                    } else {
                      provider.load();
                    }
                  },
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              sliver: CoffeeSliverGrid(coffees: results),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 56)),
        ],
      ),
    );
  }
}
