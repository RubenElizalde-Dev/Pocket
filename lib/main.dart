import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/database/database_scope.dart';
import 'core/database/pocket_database.dart';

import 'core/storage/app_preferences.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/passwords/password_repository.dart';
import 'features/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await AppPreferences.load();
  final database = PocketDatabase.encrypted();
  unawaited(
    PasswordRepository(database).migrateLegacy().catchError((Object _) {}),
  );
  runApp(PocketApp(preferences: preferences, database: database));
}

class PocketApp extends StatefulWidget {
  const PocketApp({
    super.key,
    required this.preferences,
    required this.database,
  });

  final AppPreferences preferences;
  final PocketDatabase database;

  @override
  State<PocketApp> createState() => _PocketAppState();
}

class _PocketAppState extends State<PocketApp> {
  late final ThemeController _themeController = ThemeController(
    widget.preferences,
  );

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DatabaseScope(
      database: widget.database,
      child: ThemeScope(
        controller: _themeController,
        child: ValueListenableBuilder<ThemeMode>(
          valueListenable: _themeController,
          builder: (context, themeMode, _) => MaterialApp(
            title: 'Pocket',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeMode,
            home: SplashScreen(preferences: widget.preferences),
          ),
        ),
      ),
    );
  }
}
