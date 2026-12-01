import '../data/demo_coffee_data.dart';
import '../models/coffee.dart';
import '../services/coffee_api_service.dart';

/// Where the coffee list on screen really came from.
enum CoffeeDataSource {
  /// The BREWLOG dataset (curated coffee.json on GitHub). The normal case.
  dataset,

  /// The public SampleAPIs API, used because the dataset could not be loaded.
  publicApi,

  /// Bundled sample data - only when no live source could be used.
  demo,
}

class CoffeeLoadResult {
  const CoffeeLoadResult({
    required this.coffees,
    required this.source,
    required this.failedCategories,
    this.message,
    this.hiddenCount = 0,
  });

  final List<Coffee> coffees;
  final CoffeeDataSource source;

  /// Categories that could not be loaded from ANY live source.
  final List<CoffeeCategory> failedCategories;

  /// Human readable reason for a fallback.
  final String? message;

  /// Live items hidden because they are not coffee (juice, tea, lemonade...).
  final int hiddenCount;

  bool get isDemo => source == CoffeeDataSource.demo;
  bool get isPublicApi => source == CoffeeDataSource.publicApi;
}

class _Outcome {
  const _Outcome(this.category, {this.coffees = const [], this.error});

  final CoffeeCategory category;
  final List<Coffee> coffees;
  final ApiException? error;
}

/// Decides where coffee data comes from, in this order:
/// 1. the BREWLOG dataset (one JSON file with both categories),
/// 2. the public SampleAPIs API (per category),
/// 3. bundled demo data (only when nothing live is available).
class CoffeeRepository {
  CoffeeRepository(this._api);

  final CoffeeApiService _api;

  Future<CoffeeLoadResult> load() async {
    // ---- 1. BREWLOG dataset -------------------------------------------------
    String? datasetMessage;
    try {
      final dataset = await _api.fetchDataset();
      final all = [
        for (final category in CoffeeCategory.values)
          ...(dataset[category] ?? const <Coffee>[]),
      ];
      final coffees = all.where((c) => c.isCoffeeDrink).toList();
      if (coffees.isNotEmpty) {
        return CoffeeLoadResult(
          coffees: coffees,
          source: CoffeeDataSource.dataset,
          failedCategories: const [],
          hiddenCount: all.length - coffees.length,
        );
      }
      datasetMessage = 'The BREWLOG dataset contains no coffee.';
    } on ApiException catch (e) {
      datasetMessage = e.message;
    } catch (_) {
      datasetMessage = 'The BREWLOG dataset could not be read.';
    }

    // ---- 2. Public API ------------------------------------------------------
    final outcomes = await Future.wait(CoffeeCategory.values.map(_fetch));
    final loaded = <Coffee>[];
    final failed = <CoffeeCategory>[];
    String? apiMessage;
    for (final outcome in outcomes) {
      if (outcome.error != null) {
        failed.add(outcome.category);
        apiMessage ??= outcome.error!.message;
      } else {
        loaded.addAll(outcome.coffees);
      }
    }
    final live = loaded.where((c) => c.isCoffeeDrink).toList();
    final reason = '$datasetMessage ${apiMessage ?? ''}'.trim();

    if (live.isNotEmpty) {
      return CoffeeLoadResult(
        coffees: live,
        source: CoffeeDataSource.publicApi,
        failedCategories: failed,
        message: datasetMessage,
        hiddenCount: loaded.length - live.length,
      );
    }

    // ---- 3. Demo data -------------------------------------------------------
    return CoffeeLoadResult(
      coffees: demoCoffees(),
      source: CoffeeDataSource.demo,
      failedCategories: failed,
      message: reason,
    );
  }

  Future<_Outcome> _fetch(CoffeeCategory category) async {
    try {
      final items = await _api.fetchCategory(category);
      if (items.isEmpty) {
        return _Outcome(
          category,
          error: ApiException(
            ApiErrorType.empty,
            'The coffee API returned no ${category.label} coffees.',
          ),
        );
      }
      return _Outcome(category, coffees: items);
    } on ApiException catch (e) {
      return _Outcome(category, error: e);
    } catch (e) {
      return _Outcome(
        category,
        error: ApiException(
          ApiErrorType.network,
          'Unexpected error while loading ${category.label} coffees.',
        ),
      );
    }
  }
}
