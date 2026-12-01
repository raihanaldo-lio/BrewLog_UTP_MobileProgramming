import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/brew_colors.dart';
import '../../providers/coffee_provider.dart';

/// A slim, honest notice shown ONLY when the screen is not backed by the
/// normal BREWLOG dataset (public API fallback, or bundled sample data).
class DataSourceBanner extends StatelessWidget {
  const DataSourceBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final coffee = context.watch<CoffeeProvider>();
    if (coffee.isLoading || !coffee.hasProblem) return const SizedBox.shrink();

    final c = context.brew;
    final String text;
    if (coffee.isDemo) {
      text = 'Showing sample coffees - the live data could not be loaded.';
    } else if (coffee.isPublicApi) {
      text =
          'BREWLOG dataset unavailable - using the public coffee API instead.';
    } else {
      final names = coffee.failedCategories.map((e) => e.label).join(', ');
      text = 'Some coffees could not be loaded ($names).';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: tint(c.accent, 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, size: 18, color: c.accentStrong),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: context.tt.bodySmall)),
          coffee.isRefreshing
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : TextButton(
                  onPressed: () => context.read<CoffeeProvider>().load(),
                  child: const Text('Retry'),
                ),
        ],
      ),
    );
  }
}
