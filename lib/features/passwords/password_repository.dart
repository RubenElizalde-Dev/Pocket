import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:material_ui/material_ui.dart' show IconData, Icons;

import '../../core/database/pocket_database.dart';
import '../../core/storage/secure_store.dart';
import 'password_category.dart';
import 'password_entry.dart';
import 'password_health.dart';
import 'password_vault.dart';

class PasswordRepository {
  const PasswordRepository(
    this._db, {
    this.vault = PasswordVault.personal,
    this._store = const SecureStore(),
  });

  final PasswordVault vault;

  static const _legacyKey = 'personal_passwords_v1';
  static const _escape = r'\';

  final PocketDatabase _db;
  final SecureStore _store;

  Stream<List<PasswordEntry>> watch({
    String query = '',
    PasswordFilter filter = const PasswordFilter.all(),
    PasswordSort sort = PasswordSort.name,
  }) {
    final select = _db.select(_db.personalPasswords)
      ..where((row) => row.deletedAt.isNull() & _inVault(row));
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
    if (filter.favoritesOnly) {
      select.where((row) => row.favorite.equals(true));
    }
    final category = filter.category;
    if (category != null) {
      select.where((row) => row.category.equalsValue(category));
    }
    select.orderBy([
      (row) => OrderingTerm.desc(row.favorite),
      ...switch (sort) {
        PasswordSort.name =>
          const <OrderClauseGenerator<$PersonalPasswordsTable>>[],
        PasswordSort.mostCopied => [
          (row) => OrderingTerm.desc(row.copyCount),
          (row) => OrderingTerm.desc(row.lastUsedAt, nulls: NullsOrder.last),
        ],
        PasswordSort.recentlyUsed => [
          (row) => OrderingTerm.desc(row.lastUsedAt, nulls: NullsOrder.last),
        ],
        PasswordSort.recentlyAdded => [
          (row) => OrderingTerm.desc(row.createdAt),
        ],
        PasswordSort.recentlyUpdated => [
          (row) => OrderingTerm.desc(row.updatedAt),
        ],
      },
      (row) => OrderingTerm(expression: row.title.collate(Collate.noCase)),
    ]);
    return select.watch();
  }

  Stream<Set<PasswordCategory>> watchUsedCategories() {
    final table = _db.personalPasswords;
    final query = _db.selectOnly(table, distinct: true)
      ..addColumns([table.category])
      ..where(
        table.category.isNotNull() & table.deletedAt.isNull() & _inVault(table),
      );
    return query.watch().map(
      (rows) => {
        for (final row in rows)
          ?$PersonalPasswordsTable.$convertercategoryn.fromSql(
            row.read(table.category),
          ),
      },
    );
  }

  Stream<bool> watchHasFavorites() {
    final table = _db.personalPasswords;
    final count = table.id.count();
    final query = _db.selectOnly(table)
      ..addColumns([count])
      ..where(
        table.favorite.equals(true) &
            table.deletedAt.isNull() &
            _inVault(table),
      );
    return query.map((row) => (row.read(count) ?? 0) > 0).watchSingle();
  }

  Future<void> setFavorite(String id, bool favorite) =>
      (_db.update(_db.personalPasswords)..where((row) => row.id.equals(id)))
          .write(PersonalPasswordsCompanion(favorite: Value(favorite)));

  Future<void> recordCopy(String id) => _db.customUpdate(
    'UPDATE personal_passwords SET copy_count = copy_count + 1, '
    'last_used_at = ? WHERE id = ?',
    variables: [Variable(DateTime.now()), Variable(id)],
    updates: {_db.personalPasswords},
    updateKind: UpdateKind.update,
  );

  static Stream<int> watchActiveCount(PocketDatabase db) {
    final table = db.personalPasswords;
    final count = table.id.count();
    final query = db.selectOnly(table)
      ..addColumns([count])
      ..where(table.deletedAt.isNull());
    return query.map((row) => row.read(count) ?? 0).watchSingle();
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
    if (previous == null) {
      await _db
          .into(_db.personalPasswords)
          .insert(_companion(entry).copyWith(vault: Value(vault)));
    } else {
      await (_db.update(
        _db.personalPasswords,
      )..where((row) => row.id.equals(entry.id))).write(
        PersonalPasswordsCompanion(
          title: Value(entry.title),
          username: Value(entry.username),
          password: Value(entry.password),
          website: Value(entry.website),
          notes: Value(entry.notes),
          updatedAt: Value(entry.updatedAt),
          icon: Value(entry.icon),
          category: Value(entry.category),
        ),
      );
    }
  });

  static const trashDays = 30;

  Stream<List<PasswordEntry>> watchTrash() {
    return (_db.select(_db.personalPasswords)
          ..where((row) => row.deletedAt.isNotNull() & _inVault(row))
          ..orderBy([(row) => OrderingTerm.desc(row.deletedAt)]))
        .watch();
  }

  Stream<int> watchTrashCount() {
    final table = _db.personalPasswords;
    final count = table.id.count();
    final query = _db.selectOnly(table)
      ..addColumns([count])
      ..where(table.deletedAt.isNotNull() & _inVault(table));
    return query.map((row) => row.read(count) ?? 0).watchSingle();
  }

  static DateTime purgeDate(DateTime deletedAt) =>
      deletedAt.add(const Duration(days: trashDays));

  Future<void> moveToTrash(String id) => _setDeletedAt(id, DateTime.now());

  Future<void> restore(String id) => _setDeletedAt(id, null);

  Future<void> _setDeletedAt(String id, DateTime? value) =>
      (_db.update(_db.personalPasswords)..where((row) => row.id.equals(id)))
          .write(PersonalPasswordsCompanion(deletedAt: Value(value)));

  Future<void> deleteForever(String id) =>
      _deleteWhere((row) => row.id.equals(id) & row.deletedAt.isNotNull());

  Future<void> emptyTrash() =>
      _deleteWhere((row) => row.deletedAt.isNotNull() & _inVault(row));

  Expression<bool> _inVault($PersonalPasswordsTable row) =>
      row.vault.equalsValue(vault);

  Future<void> purgeExpired([DateTime? now]) {
    final limit = (now ?? DateTime.now()).subtract(
      const Duration(days: trashDays),
    );
    return _deleteWhere(
      (row) =>
          row.deletedAt.isNotNull() & row.deletedAt.isSmallerThanValue(limit),
    );
  }

  Future<void> _deleteWhere(
    Expression<bool> Function($PersonalPasswordsTable row) filter,
  ) => _db.transaction(() async {
    final ids =
        await (_db.selectOnly(_db.personalPasswords)
              ..addColumns([_db.personalPasswords.id])
              ..where(filter(_db.personalPasswords)))
            .map((row) => row.read(_db.personalPasswords.id)!)
            .get();
    if (ids.isEmpty) return;
    await (_db.delete(
      _db.passwordHistory,
    )..where((row) => row.entryId.isIn(ids))).go();
    await (_db.delete(
      _db.personalPasswords,
    )..where((row) => row.id.isIn(ids))).go();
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
        category: Value(entry.category),
        favorite: Value(entry.favorite),
        copyCount: Value(entry.copyCount),
        lastUsedAt: Value(entry.lastUsedAt),
        deletedAt: Value(entry.deletedAt),
        vault: Value(entry.vault),
      );
}

enum PasswordSort {
  name('Nombre (A-Z)', Icons.sort_by_alpha_rounded),
  mostCopied('Más copiadas', Icons.content_copy_rounded),
  recentlyUsed('Usadas recientemente', Icons.history_rounded),
  recentlyAdded('Agregadas recientemente', Icons.fiber_new_rounded),
  recentlyUpdated('Modificadas recientemente', Icons.edit_calendar_rounded);

  const PasswordSort(this.label, this.icon);

  final String label;
  final IconData icon;
}

class PasswordFilter {
  const PasswordFilter.all() : favoritesOnly = false, category = null;
  const PasswordFilter.favorites() : favoritesOnly = true, category = null;
  const PasswordFilter.category(PasswordCategory this.category)
    : favoritesOnly = false;

  final bool favoritesOnly;
  final PasswordCategory? category;

  bool get isAll => !favoritesOnly && category == null;

  @override
  bool operator ==(Object other) =>
      other is PasswordFilter &&
      other.favoritesOnly == favoritesOnly &&
      other.category == category;

  @override
  int get hashCode => Object.hash(favoritesOnly, category);
}
