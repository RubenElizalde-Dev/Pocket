import 'package:material_ui/material_ui.dart';

import '../storage/app_preferences.dart';

class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController(this._preferences) : super(_preferences.themeMode);

  final AppPreferences _preferences;

  Future<void> setMode(ThemeMode mode) async {
    value = mode;
    await _preferences.setThemeMode(mode);
  }
}

class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeScope>()!.notifier!;
}
