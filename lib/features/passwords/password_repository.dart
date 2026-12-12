import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/database/pocket_database.dart';
import '../../core/storage/secure_store.dart';
import 'password_entry.dart';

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

  Future<void> save(PasswordEntry entry) =>
      _db.into(_db.personalPasswords).insertOnConflictUpdate(_companion(entry));

  Future<void> delete(String id) => (_db.delete(
    _db.personalPasswords,
  )..where((row) => row.id.equals(id))).go();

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
      );
}
