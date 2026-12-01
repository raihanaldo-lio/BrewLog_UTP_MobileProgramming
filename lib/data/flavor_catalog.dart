/// Flavor profile for a coffee.
///
/// IMPORTANT: the public coffee API does NOT provide flavor data. These
/// profiles are curated/derived locally by BREWLOG (see [FlavorCatalog]) and
/// the UI labels them as such.
class FlavorProfile {
  const FlavorProfile({
    required this.notes,
    required this.body,
    required this.sweetness,
    required this.bitterness,
    required this.acidity,
  });

  final List<String> notes;

  /// All intensities are 0.0 - 1.0.
  final double body;
  final double sweetness;
  final double bitterness;
  final double acidity;
}

class FlavorCatalog {
  const FlavorCatalog._();

  // Hand-curated profiles for classic drinks. Order matters: first match wins.
  static const List<MapEntry<String, FlavorProfile>> _curated = [
    MapEntry(
      'flat white',
      FlavorProfile(
        notes: ['Velvety', 'Smooth', 'Nutty'],
        body: 0.7,
        sweetness: 0.35,
        bitterness: 0.5,
        acidity: 0.3,
      ),
    ),
    MapEntry(
      'cold brew',
      FlavorProfile(
        notes: ['Smooth', 'Chocolatey', 'Low acid'],
        body: 0.6,
        sweetness: 0.3,
        bitterness: 0.4,
        acidity: 0.2,
      ),
    ),
    MapEntry(
      'mocha',
      FlavorProfile(
        notes: ['Chocolate', 'Creamy', 'Rich'],
        body: 0.75,
        sweetness: 0.75,
        bitterness: 0.4,
        acidity: 0.2,
      ),
    ),
    MapEntry(
      'cortado',
      FlavorProfile(
        notes: ['Balanced', 'Silky', 'Roasty'],
        body: 0.7,
        sweetness: 0.3,
        bitterness: 0.55,
        acidity: 0.35,
      ),
    ),
    MapEntry(
      'cappuccino',
      FlavorProfile(
        notes: ['Foamy', 'Creamy', 'Balanced'],
        body: 0.65,
        sweetness: 0.4,
        bitterness: 0.45,
        acidity: 0.3,
      ),
    ),
    MapEntry(
      'macchiato',
      FlavorProfile(
        notes: ['Bold', 'Velvety', 'Roasty'],
        body: 0.75,
        sweetness: 0.3,
        bitterness: 0.65,
        acidity: 0.4,
      ),
    ),
    MapEntry(
      'latte',
      FlavorProfile(
        notes: ['Creamy', 'Mellow', 'Milky sweet'],
        body: 0.6,
        sweetness: 0.5,
        bitterness: 0.3,
        acidity: 0.25,
      ),
    ),
    MapEntry(
      'americano',
      FlavorProfile(
        notes: ['Roasty', 'Clean', 'Smooth'],
        body: 0.5,
        sweetness: 0.15,
        bitterness: 0.65,
        acidity: 0.5,
      ),
    ),
    MapEntry(
      'espresso',
      FlavorProfile(
        notes: ['Roasty', 'Bold', 'Caramelised'],
        body: 0.9,
        sweetness: 0.2,
        bitterness: 0.85,
        acidity: 0.55,
      ),
    ),
  ];

  /// Returns a curated profile when the drink name is recognised, otherwise a
  /// profile derived from the ingredient list.
  static FlavorProfile forCoffee(String title, List<String> ingredients) {
    final name = title.toLowerCase();
    for (final entry in _curated) {
      if (name.contains(entry.key)) return entry.value;
    }
    return _derive(name, ingredients.join(' ').toLowerCase());
  }

  static bool _any(String text, List<String> words) =>
      words.any((w) => text.contains(w));

  static FlavorProfile _derive(String name, String ingredients) {
    final text = '$name $ingredients';
    final milk = _any(text, ['milk', 'cream', 'foam', 'condensed']);
    final choc = _any(text, ['chocolate', 'cocoa', 'mocha']);
    final caramel = _any(text, ['caramel', 'toffee']);
    final vanilla = text.contains('vanilla');
    final sweet =
        _any(text, ['syrup', 'sugar', 'honey', 'sweet']) || caramel || vanilla;
    final spice = _any(text, ['cinnamon', 'spice', 'nutmeg', 'cardamom']);
    final booze = _any(text, ['whiskey', 'whisky', 'liqueur', 'rum', 'brandy']);
    final iced = _any(text, ['ice', 'iced', 'cold']);

    final notes = <String>[
      if (milk) 'Creamy',
      if (choc) 'Chocolate',
      if (caramel) 'Caramel',
      if (vanilla) 'Vanilla',
      if (sweet && !caramel && !vanilla) 'Sweet',
      if (spice) 'Spiced',
      if (booze) 'Boozy',
      if (iced) 'Refreshing',
    ];
    if (notes.length < 2) notes.add('Roasty');
    if (notes.length < 2) notes.add('Bold');

    double clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

    return FlavorProfile(
      notes: notes.take(4).toList(),
      body: clamp01(milk ? 0.7 : 0.55),
      sweetness: clamp01(
        0.2 + (milk ? 0.2 : 0) + (choc ? 0.25 : 0) + (sweet ? 0.3 : 0),
      ),
      bitterness: clamp01(
        0.8 - (milk ? 0.3 : 0) - (choc ? 0.1 : 0) - (sweet ? 0.15 : 0),
      ),
      acidity: clamp01(milk ? 0.25 : 0.5),
    );
  }
}
