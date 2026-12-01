import '../data/flavor_catalog.dart';

enum CoffeeCategory {
  hot('Hot', 'hot'),
  iced('Iced', 'iced');

  const CoffeeCategory(this.label, this.apiPath);

  final String label;

  /// Path segment of the public API: `<base>/<apiPath>`.
  final String apiPath;

  static CoffeeCategory fromName(String? name) {
    return CoffeeCategory.values.firstWhere(
      (c) => c.name == name,
      orElse: () => CoffeeCategory.hot,
    );
  }
}

/// A coffee shown in Discovery. Pure Dart, no Flutter imports.
class Coffee {
  Coffee({
    required this.id,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.category,
    this.imageUrl,
    this.isDemo = false,
  });

  final String id;
  final String title;
  final String description;
  final List<String> ingredients;
  final CoffeeCategory category;
  final String? imageUrl;

  /// True for the bundled fallback data (never for live API data).
  final bool isDemo;

  /// Parses one item of the public API (`/hot` or `/iced`).
  /// Throws [FormatException] when the item is unusable.
  factory Coffee.fromApi(Map<String, dynamic> json, CoffeeCategory category) {
    final title = (json['title'] ?? json['name'])?.toString().trim() ?? '';
    if (title.isEmpty) {
      throw const FormatException('Coffee entry without a title');
    }
    final slug = title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final rawId = json['id']?.toString().trim();
    final id =
        '${category.name}-${(rawId == null || rawId.isEmpty) ? slug : rawId}';

    final rawIngredients = json['ingredients'];
    final ingredients = <String>[];
    if (rawIngredients is List) {
      for (final item in rawIngredients) {
        final text = item?.toString().trim() ?? '';
        if (text.isNotEmpty) ingredients.add(text);
      }
    } else if (rawIngredients is String) {
      ingredients.addAll(
        rawIngredients
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty),
      );
    }

    return Coffee(
      id: id,
      title: title,
      description: (json['description']?.toString().trim().isNotEmpty ?? false)
          ? json['description'].toString().trim()
          : 'A $title, served ${category.label.toLowerCase()}.',
      ingredients: ingredients,
      category: _inferCategory(category, title, ingredients),
      imageUrl: _cleanImageUrl(json['image']),
    );
  }

  /// Used for favorites persistence.
  factory Coffee.fromJson(Map<String, dynamic> json) {
    return Coffee(
      id: json['id'].toString(),
      title: json['title'].toString(),
      description: (json['description'] ?? '').toString(),
      ingredients: ((json['ingredients'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      category: CoffeeCategory.fromName(json['category']?.toString()),
      imageUrl: json['imageUrl']?.toString(),
      isDemo: json['isDemo'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'ingredients': ingredients,
    'category': category.name,
    'imageUrl': imageUrl,
    'isDemo': isDemo,
  };

  /// The public API lists some iced drinks (Iced Latte, Frozen Lemonade...)
  /// under /hot. The id keeps the API's own category (so ids stay unique), but
  /// the category shown to the user is corrected from the name/ingredients.
  static CoffeeCategory _inferCategory(
    CoffeeCategory apiCategory,
    String title,
    List<String> ingredients,
  ) {
    if (apiCategory == CoffeeCategory.iced) return CoffeeCategory.iced;
    final name = title.toLowerCase();
    const coldWords = ['iced', 'frozen', 'blended', 'cold brew'];
    final coldName = coldWords.any(name.contains);
    final hasIce = ingredients.any((i) => i.toLowerCase().trim() == 'ice');
    return (coldName || hasIce) ? CoffeeCategory.iced : apiCategory;
  }

  static String? _cleanImageUrl(Object? value) {
    final url = value?.toString().trim();
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('https://')) return url;
    if (url.startsWith('http://')) return 'https://${url.substring(7)}';
    return null;
  }

  // ---- Derived data -------------------------------------------------------

  String get _haystack =>
      '${title.toLowerCase()} ${ingredients.join(' ').toLowerCase()}';

  bool get hasMilk => const [
    'milk',
    'cream',
    'foam',
    'condensed',
  ].any((w) => _haystack.contains(w));

  bool get hasChocolate =>
      const ['chocolate', 'cocoa', 'mocha'].any((w) => _haystack.contains(w));

  /// Labels used by the Explore filters. Derived locally from the API fields.
  late final List<String> labels = <String>[
    category.label,
    hasMilk ? 'Milk-based' : 'Black',
    if (hasChocolate) 'Chocolate',
  ];

  /// Curated / derived locally - NOT API data.
  late final FlavorProfile flavor = FlavorCatalog.forCoffee(title, ingredients);

  /// True when the drink really contains coffee. The public dataset also lists
  /// juice, lemonade and tea, which do not belong in a coffee app.
  bool get isCoffeeDrink => ingredients.any((item) {
    final text = item.toLowerCase();
    return text.contains('coffee') ||
        text.contains('espresso') ||
        text.contains('ristretto') ||
        text.contains('brew');
  });

  /// A one-line teaser for cards.
  String get shortDescription {
    final text = description.trim();
    if (text.length <= 110) return text;
    final cut = text.substring(0, 110);
    final lastSpace = cut.lastIndexOf(' ');
    return '${cut.substring(0, lastSpace > 60 ? lastSpace : 110)}...';
  }

  String get ingredientsLine => ingredients.take(3).join(' · ');

  @override
  bool operator ==(Object other) => other is Coffee && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
