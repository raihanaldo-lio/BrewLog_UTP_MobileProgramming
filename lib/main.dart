import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/coffee_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/journal_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/theme_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/coffee_repository.dart';
import 'repositories/favorites_repository.dart';
import 'repositories/journal_repository.dart';
import 'repositories/settings_repository.dart';
import 'router.dart';
import 'services/coffee_api_service.dart';
import 'services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Local persistence (browser localStorage) is ready before the first frame,
  // so the saved theme, favorites and journal never "flash" in late.
  final storage = await LocalStorageService.create();

  final authProvider = AuthProvider(AuthRepository(storage));
  final themeProvider = ThemeProvider(SettingsRepository(storage));
  final favoritesProvider = FavoritesProvider(FavoritesRepository(storage));
  final journalProvider = JournalProvider(JournalRepository(storage));

  final notificationProvider = NotificationProvider(
    SettingsRepository(storage),
    journalProvider,
  )..start();

  // Public API data loads in the background; screens show skeletons meanwhile.
  final coffeeProvider = CoffeeProvider(CoffeeRepository(CoffeeApiService()))
    ..load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<NotificationProvider>.value(
          value: notificationProvider,
        ),
        ChangeNotifierProvider<FavoritesProvider>.value(
          value: favoritesProvider,
        ),
        ChangeNotifierProvider<JournalProvider>.value(value: journalProvider),
        ChangeNotifierProvider<CoffeeProvider>.value(value: coffeeProvider),
      ],
      child: BrewlogApp(router: buildRouter(authProvider)),
    ),
  );
}
