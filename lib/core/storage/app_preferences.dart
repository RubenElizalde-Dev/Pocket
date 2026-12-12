import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences(this._prefs);

  static const _privacyIntroSeenKey = 'privacy_intro_seen';
  static const _themeModeKey = 'theme_mode';
  static const _onlineIconsKey = 'online_icons';
  static const _generatorKey = 'generator_options';
  static const _passwordSortKey = 'password_sort';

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

  String? get passwordSort => _prefs.getString(_passwordSortKey);

  Future<void> setPasswordSort(String name) =>
      _prefs.setString(_passwordSortKey, name);

  String? get generatorOptions => _prefs.getString(_generatorKey);

  Future<void> setGeneratorOptions(String json) =>
      _prefs.setString(_generatorKey, json);

  late final ValueNotifier<bool> onlineIcons = ValueNotifier(
    _prefs.getBool(_onlineIconsKey) ?? false,
  );

  Future<void> setOnlineIcons(bool enabled) async {
    onlineIcons.value = enabled;
    await _prefs.setBool(_onlineIconsKey, enabled);
  }
}

class PreferencesScope extends InheritedWidget {
  const PreferencesScope({
    super.key,
    required this.preferences,
    required super.child,
  });

  final AppPreferences preferences;

  static AppPreferences of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PreferencesScope>()!.preferences;

  @override
  bool updateShouldNotify(PreferencesScope oldWidget) =>
      preferences != oldWidget.preferences;
}
