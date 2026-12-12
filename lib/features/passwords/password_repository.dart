import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/database/pocket_database.dart';
import '../../core/storage/secure_store.dart';
import 'password_entry.dart';
import 'password_health.dart';

class PasswordRepository {
  const PasswordRepository(this._db, [this._store = const SecureStore()]);

  static const _legacyKey = 'personal_passwords_v1';
  static const _escape = r'\';

  final PocketDatabase _db;
  final SecureStore _store;

  Stream<List<PasswordEntry>> watch({String query = ''}) {
    final select = _db.select(_db.personalPasswords);
    final text = query.trim();
    if (text.isNotEmpty) {
      final pattern =
          '%${text.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '$_escape${m[0]}')}%';
      select.where(
        (row) =>
            row.title.like(pattern, escapeChar: _escape) |
            row.username.like(pattern, escapeChar: _escape) |
            row.website.like(pattern, escapeChar: _escape),
      );
    }
    select.orderBy([
      (row) => OrderingTerm(expression: row.title.collate(Collate.noCase)),
    ]);
    return select.watch();
  }

  Stream<PasswordHealthReport> watchHealth() => watch().asyncMap(
    (entries) async => PasswordHealthReport.analyze(
      entries,
      await lastPasswordChanges(),
      DateTime.now(),
    ),
  );

  Future<Map<String, DateTime>> lastPasswordChanges() async {
    final history = _db.passwordHistory;
    final latest = history.changedAt.max();
    final query = _db.selectOnly(history)
      ..addColumns([history.entryId, latest])
      ..where(history.field.equalsValue(PasswordField.password))
      ..groupBy([history.entryId]);
    final rows = await query.get();
    return {
      for (final row in rows) row.read(history.entryId)!: row.read(latest)!,
    };
  }

  Stream<List<PasswordChange>> watchHistory(String entryId) {
    return (_db.select(_db.passwordHistory)
          ..where((row) => row.entryId.equals(entryId))
          ..orderBy([
            (row) => OrderingTerm.desc(row.changedAt),
            (row) => OrderingTerm.desc(row.id),
          ]))
        .watch();
  }

  Future<void> save(PasswordEntry entry) => _db.transaction(() async {
    final previous = await (_db.select(
      _db.personalPasswords,
    )..where((row) => row.id.equals(entry.id))).getSingleOrNull();
    if (previous != null) {
      final changedAt = DateTime.now();
      if (previous.username != entry.username) {
        await _recordChange(
          entry.id,
          PasswordField.username,
          previous.username,
          changedAt,
        );
      }
      if (previous.password != entry.password) {
        await _recordChange(
          entry.id,
          PasswordField.password,
          previous.password,
          changedAt,
        );
      }
    }
    await _db
        .into(_db.personalPasswords)
        .insertOnConflictUpdate(_companion(entry));
  });

  Future<void> delete(String id) => _db.transaction(() async {
    await (_db.delete(
      _db.passwordHistory,
    )..where((row) => row.entryId.equals(id))).go();
    await (_db.delete(
      _db.personalPasswords,
    )..where((row) => row.id.equals(id))).go();
  });

  Future<void> _recordChange(
    String entryId,
    PasswordField field,
    String oldValue,
    DateTime changedAt,
  ) => _db
      .into(_db.passwordHistory)
      .insert(
        PasswordHistoryCompanion.insert(
          entryId: entryId,
          field: field,
          oldValue: oldValue,
          changedAt: changedAt,
        ),
      );

  Future<void> migrateLegacy() async {
    final raw = await _store.read(_legacyKey);
    if (raw == null) return;
    if (raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      await _db.batch((batch) {
        batch.insertAll(_db.personalPasswords, [
          for (final item in decoded)
            _companion(PasswordEntry.fromJson(item as Map<String, dynamic>)),
        ], mode: InsertMode.insertOrIgnore);
      });
    }
    await _store.delete(_legacyKey);
  }

  PersonalPasswordsCompanion _companion(PasswordEntry entry) =>
      PersonalPasswordsCompanion.insert(
        id: entry.id,
        title: entry.title,
        username: Value(entry.username),
        password: entry.password,
        website: Value(entry.website),
        notes: Value(entry.notes),
        createdAt: entry.createdAt,
        updatedAt: entry.updatedAt,
        icon: Value(entry.icon),
      );
}
