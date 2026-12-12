import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences(this._prefs);

  static const _privacyIntroSeenKey = 'privacy_intro_seen';
  static const _themeModeKey = 'theme_mode';

  final SharedPreferences _prefs;

  static Future<AppPreferences> load() async =>
      AppPreferences(await SharedPreferences.getInstance());

  bool get privacyIntroSeen => _prefs.getBool(_privacyIntroSeenKey) ?? false;

  Future<void> markPrivacyIntroSeen() =>
      _prefs.setBool(_privacyIntroSeenKey, true);

  ThemeMode get themeMode {
    final stored = _prefs.getString(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == stored,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeModeKey, mode.name);
}
