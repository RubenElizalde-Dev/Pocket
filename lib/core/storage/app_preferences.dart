import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences(this._prefs);

  static const _privacyIntroSeenKey = 'privacy_intro_seen';
  static const _themeModeKey = 'theme_mode';
  static const _onlineIconsKey = 'online_icons';
  static const _generatorKey = 'generator_options';
  static const _passwordSortKey = 'password_sort';
  static const _lastBackupKey = 'last_backup_at';
  static const _backupEveryKey = 'backup_reminder_days';
  static const _backupSnoozeKey = 'backup_reminder_snoozed_until';
  static const _reminderLockTextKey = 'reminder_lock_screen_text';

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

  DateTime? get lastBackupAt {
    final raw = _prefs.getString(_lastBackupKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setLastBackupAt(DateTime value) =>
      _prefs.setString(_lastBackupKey, value.toUtc().toIso8601String());

  bool get reminderTextOnLockScreen =>
      _prefs.getBool(_reminderLockTextKey) ?? true;

  Future<void> setReminderTextOnLockScreen(bool value) =>
      _prefs.setBool(_reminderLockTextKey, value);

  int get backupReminderDays => _prefs.getInt(_backupEveryKey) ?? 30;

  Future<void> setBackupReminderDays(int days) =>
      _prefs.setInt(_backupEveryKey, days);

  DateTime? get backupSnoozedUntil {
    final raw = _prefs.getString(_backupSnoozeKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> snoozeBackupReminder(Duration duration) => _prefs.setString(
    _backupSnoozeKey,
    DateTime.now().add(duration).toUtc().toIso8601String(),
  );

  bool backupReminderDue([DateTime? now]) {
    final days = backupReminderDays;
    if (days <= 0) return false;
    final current = now ?? DateTime.now();
    final snoozed = backupSnoozedUntil;
    if (snoozed != null && current.isBefore(snoozed)) return false;
    final last = lastBackupAt;
    return last == null || current.difference(last).inDays >= days;
  }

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
