import '../models/coffee.dart';

/// Bundled demo coffees.
///
/// These are used ONLY when the live public API cannot be reached (offline,
/// blocked, or empty response). Every item is flagged `isDemo: true` and the UI
/// shows a visible banner whenever this data is on screen, so it is never
/// presented as live API data.
List<Coffee> demoCoffees() => <Coffee>[
  Coffee(
    id: 'demo-espresso',
    title: 'Espresso',
    description: 'A small, concentrated shot pulled under pressure. Thick crema, deep roast and a long, syrupy finish.',
    ingredients: const ['Espresso'],
    category: CoffeeCategory.hot,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-americano',
    title: 'Americano',
    description: 'Espresso lengthened with hot water for a clean, mellow cup that keeps the character of the roast.',
    ingredients: const ['Espresso', 'Hot water'],
    category: CoffeeCategory.hot,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-cappuccino',
    title: 'Cappuccino',
    description: 'Equal parts espresso, steamed milk and airy foam. Balanced, soft and best enjoyed while the foam is fresh.',
    ingredients: const ['Espresso', 'Steamed milk', 'Milk foam'],
    category: CoffeeCategory.hot,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-latte',
    title: 'Latte',
    description: 'A generous pour of steamed milk over espresso, finished with a thin layer of foam. Gentle and creamy.',
    ingredients: const ['Espresso', 'Steamed milk', 'Milk foam'],
    category: CoffeeCategory.hot,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-flat-white',
    title: 'Flat White',
    description: 'Double ristretto with silky microfoam. Stronger and more velvety than a latte, with very little froth.',
    ingredients: const ['Double ristretto', 'Steamed milk'],
    category: CoffeeCategory.hot,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-mocha',
    title: 'Mocha',
    description: 'Espresso, bittersweet chocolate and steamed milk. Dessert-like without losing the coffee backbone.',
    ingredients: const [
      'Espresso',
      'Chocolate',
      'Steamed milk',
      'Whipped cream',
    ],
    category: CoffeeCategory.hot,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-cortado',
    title: 'Cortado',
    description: 'Espresso "cut" with an equal amount of warm milk to soften acidity while staying bold.',
    ingredients: const ['Espresso', 'Warm milk'],
    category: CoffeeCategory.hot,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-macchiato',
    title: 'Macchiato',
    description: 'A shot of espresso "marked" with a spoonful of foam. Intense, with just a hint of sweetness.',
    ingredients: const ['Espresso', 'Milk foam'],
    category: CoffeeCategory.hot,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-iced-latte',
    title: 'Iced Latte',
    description: 'Chilled espresso and cold milk poured over ice. Smooth, refreshing and easy to drink on a warm day.',
    ingredients: const ['Espresso', 'Cold milk', 'Ice'],
    category: CoffeeCategory.iced,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-cold-brew',
    title: 'Cold Brew',
    description: 'Coarse grounds steeped in cold water for many hours. Low acidity, chocolatey and naturally smooth.',
    ingredients: const ['Cold brew concentrate', 'Water', 'Ice'],
    category: CoffeeCategory.iced,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-iced-americano',
    title: 'Iced Americano',
    description: 'Espresso over cold water and ice. Crisp, bright and refreshingly bitter.',
    ingredients: const ['Espresso', 'Cold water', 'Ice'],
    category: CoffeeCategory.iced,
    isDemo: true,
  ),
  Coffee(
    id: 'demo-iced-mocha',
    title: 'Iced Mocha',
    description: 'Cold milk, chocolate sauce and espresso over ice, topped with whipped cream.',
    ingredients: const [
      'Espresso',
      'Chocolate sauce',
      'Cold milk',
      'Ice',
      'Whipped cream',
    ],
    category: CoffeeCategory.iced,
    isDemo: true,
  ),
];
