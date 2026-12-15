import 'package:drift/drift.dart';

import '../../core/database/pocket_database.dart';
import '../../core/utils/random_hex.dart';
import 'reminder_style.dart';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

class ReminderAlert {
  const ReminderAlert({
    required this.reminder,
    required this.fireAt,
    required this.occurrence,
    required this.daysBefore,
  });

  final Reminder reminder;
  final DateTime fireAt;
  final DateTime occurrence;
  final int daysBefore;
}

abstract final class ReminderSchedule {
  static List<int> advance(Reminder reminder) {
    final values =
        reminder.advanceDays
            .split(',')
            .map((v) => int.tryParse(v.trim()))
            .whereType<int>()
            .where((v) => v >= 0)
            .toSet()
            .toList()
          ..sort();
    return values.isEmpty ? const [0] : values;
  }

  static String encodeAdvance(Iterable<int> days) {
    final values = days.where((v) => v >= 0).toSet().toList()..sort();
    return (values.isEmpty ? const [0] : values).join(',');
  }

  static DateTime _clamped(DateTime base, int year, int month) {
    final last = DateTime(year, month + 1, 0).day;
    final day = base.day > last ? last : base.day;
    return DateTime(year, month, day, base.hour, base.minute);
  }

  static DateTime occurrenceAt(Reminder reminder, int index) {
    final base = reminder.startsAt;
    return switch (reminder.repeat) {
      ReminderRepeat.none => base,
      ReminderRepeat.daily => DateTime(
        base.year,
        base.month,
        base.day + index,
        base.hour,
        base.minute,
      ),
      ReminderRepeat.weekly => DateTime(
        base.year,
        base.month,
        base.day + index * 7,
        base.hour,
        base.minute,
      ),
      ReminderRepeat.monthly => _clamped(base, base.year, base.month + index),
      ReminderRepeat.yearly => _clamped(base, base.year + index, base.month),
    };
  }

  static Iterable<DateTime> occurrencesFrom(
    Reminder reminder,
    DateTime from,
  ) sync* {
    final base = reminder.startsAt;
    if (reminder.repeat == ReminderRepeat.none) {
      if (!base.isBefore(from)) yield base;
      return;
    }
    final days = _day(from).difference(_day(base)).inDays;
    final months = (from.year - base.year) * 12 + from.month - base.month;
    var index = switch (reminder.repeat) {
      ReminderRepeat.daily => days,
      ReminderRepeat.weekly => days ~/ 7,
      ReminderRepeat.monthly => months,
      ReminderRepeat.yearly => from.year - base.year,
      ReminderRepeat.none => 0,
    };
    if (index < 0) index = 0;
    while (true) {
      final occurrence = occurrenceAt(reminder, index);
      if (!occurrence.isBefore(from)) yield occurrence;
      index++;
    }
  }

  static DateTime? next(Reminder reminder, [DateTime? now]) {
    if (reminder.doneAt != null) return null;
    final today = _day(now ?? DateTime.now());
    for (final occurrence in occurrencesFrom(reminder, today)) {
      return occurrence;
    }
    return null;
  }

  static int? daysUntil(Reminder reminder, [DateTime? now]) {
    final current = now ?? DateTime.now();
    final occurrence = next(reminder, current);
    if (occurrence == null) return null;
    return _day(occurrence).difference(_day(current)).inDays;
  }

  static int? yearsAt(Reminder reminder, DateTime occurrence) {
    if (!reminder.kind.countsYears || !reminder.knowsYear) return null;
    final years = occurrence.year - reminder.startsAt.year;
    return years > 0 ? years : null;
  }

  static int _occurrenceLimit(ReminderRepeat repeat) => switch (repeat) {
    ReminderRepeat.none => 1,
    ReminderRepeat.daily => 10,
    ReminderRepeat.weekly => 5,
    ReminderRepeat.monthly => 3,
    ReminderRepeat.yearly => 2,
  };

  static List<ReminderAlert> alerts(
    Iterable<Reminder> reminders, {
    DateTime? now,
    int limit = 300,
  }) {
    final current = now ?? DateTime.now();
    final result = <ReminderAlert>[];
    for (final reminder in reminders) {
      if (!reminder.enabled || reminder.doneAt != null) continue;
      final days = advance(reminder);
      final maxBefore = days.last;
      var taken = 0;
      for (final occurrence in occurrencesFrom(reminder, _day(current))) {
        if (taken >= _occurrenceLimit(reminder.repeat)) break;
        taken++;
        for (final before in days) {
          final fireAt = DateTime(
            occurrence.year,
            occurrence.month,
            occurrence.day - before,
            occurrence.hour,
            occurrence.minute,
          );
          if (fireAt.isAfter(current)) {
            result.add(
              ReminderAlert(
                reminder: reminder,
                fireAt: fireAt,
                occurrence: occurrence,
                daysBefore: before,
              ),
            );
          }
        }
        if (occurrence.difference(current).inDays > 400 + maxBefore) break;
      }
    }
    result.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    return result.length > limit ? result.sublist(0, limit) : result;
  }
}

class ReminderRepository {
  const ReminderRepository(this._db);

  final PocketDatabase _db;

  Stream<List<Reminder>> watchAll() => (_db.select(
    _db.reminders,
  )..orderBy([(r) => OrderingTerm.asc(r.title)])).watch();

  Future<List<Reminder>> loadAll() => _db.select(_db.reminders).get();

  Future<Reminder> save({
    Reminder? existing,
    required String title,
    required ReminderKind kind,
    required DateTime startsAt,
    required ReminderRepeat repeat,
    required List<int> advanceDays,
    bool knowsYear = true,
    String notes = '',
  }) async {
    final now = DateTime.now();
    final reminder = Reminder(
      id: existing?.id ?? randomHex(16),
      title: title,
      kind: kind,
      startsAt: startsAt,
      repeat: repeat,
      advanceDays: ReminderSchedule.encodeAdvance(advanceDays),
      knowsYear: knowsYear,
      enabled: existing?.enabled ?? true,
      doneAt: null,
      notes: notes,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await _db.into(_db.reminders).insertOnConflictUpdate(reminder);
    return reminder;
  }

  Future<void> setEnabled(String id, bool enabled) =>
      _update(id, RemindersCompanion(enabled: Value(enabled)));

  Future<void> setDone(String id, bool done) => _update(
    id,
    RemindersCompanion(doneAt: Value(done ? DateTime.now() : null)),
  );

  Future<void> _update(String id, RemindersCompanion changes) =>
      (_db.update(_db.reminders)..where((r) => r.id.equals(id))).write(
        changes.copyWith(updatedAt: Value(DateTime.now())),
      );

  Future<void> restore(Reminder reminder) =>
      _db.into(_db.reminders).insertOnConflictUpdate(reminder);

  Future<void> delete(String id) =>
      (_db.delete(_db.reminders)..where((r) => r.id.equals(id))).go();
}
