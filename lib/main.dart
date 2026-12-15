import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/database/database_scope.dart';
import 'core/database/pocket_database.dart';
import 'core/security/app_lock.dart';
import 'core/security/app_lock_controller.dart';
import 'core/security/authenticator.dart';
import 'core/storage/app_preferences.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/passwords/password_repository.dart';
import 'features/reminders/reminder_notifications.dart';
import 'features/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await AppPreferences.load();
  ReminderNotifications.instance = ReminderNotifications.device()
    ..showOnLockScreen = preferences.reminderTextOnLockScreen;
  final database = PocketDatabase.encrypted();
  final repository = PasswordRepository(database);
  unawaited(
    repository
        .migrateLegacy()
        .then((_) => repository.purgeExpired())
        .catchError((Object _) {}),
  );
  runApp(PocketApp(preferences: preferences, database: database));
}

class PocketApp extends StatefulWidget {
  const PocketApp({
    super.key,
    required this.preferences,
    required this.database,
    this.authenticator,
  });

  final AppPreferences preferences;
  final PocketDatabase database;
  final Authenticator? authenticator;

  @override
  State<PocketApp> createState() => _PocketAppState();
}

class _PocketAppState extends State<PocketApp> {
  late final ThemeController _themeController = ThemeController(
    widget.preferences,
  );
  late final AppLockController _lockController = AppLockController(
    authenticator: widget.authenticator,
  );

  @override
  void dispose() {
    _themeController.dispose();
    _lockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PreferencesScope(
      preferences: widget.preferences,
      child: AppLockScope(
        controller: _lockController,
        child: DatabaseScope(
          database: widget.database,
          child: ReminderSync(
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
                  builder: (context, child) =>
                      AppLockGate(controller: _lockController, child: child!),
                  home: SplashScreen(preferences: widget.preferences),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
