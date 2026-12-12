import 'password_entry.dart';
import 'password_strength.dart';

class AgedPassword {
  const AgedPassword(this.entry, this.since);

  final PasswordEntry entry;
  final DateTime since;
}

class PasswordHealthReport {
  const PasswordHealthReport({
    required this.total,
    required this.weak,
    required this.reused,
    required this.old,
  });

  static const maxAge = Duration(days: 365);

  factory PasswordHealthReport.analyze(
    List<PasswordEntry> entries,
    Map<String, DateTime> lastPasswordChange,
    DateTime now,
  ) {
    final weak = [
      for (final e in entries)
        if (PasswordStrengthMeter.evaluate(e.password) == PasswordStrength.weak)
          e,
    ];

    final byPassword = <String, List<PasswordEntry>>{};
    for (final e in entries) {
      byPassword.putIfAbsent(e.password, () => []).add(e);
    }
    final reused = [
      for (final group in byPassword.values)
        if (group.length > 1) group,
    ]..sort((a, b) => b.length.compareTo(a.length));

    final old = <AgedPassword>[
      for (final e in entries)
        if (now.difference(lastPasswordChange[e.id] ?? e.createdAt) >= maxAge)
          AgedPassword(e, lastPasswordChange[e.id] ?? e.createdAt),
    ]..sort((a, b) => a.since.compareTo(b.since));

    return PasswordHealthReport(
      total: entries.length,
      weak: weak,
      reused: reused,
      old: old,
    );
  }

  final int total;
  final List<PasswordEntry> weak;
  final List<List<PasswordEntry>> reused;
  final List<AgedPassword> old;

  Set<String> get atRiskIds => {
    for (final e in weak) e.id,
    for (final group in reused)
      for (final e in group) e.id,
    for (final a in old) a.entry.id,
  };

  int get atRisk => atRiskIds.length;

  int get healthy => total - atRisk;

  bool get allGood => atRisk == 0;
}
