import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../core/database/pocket_database.dart';

enum TransferError { wrongPassword, notPocketFile, newerVersion }

class TransferException implements Exception {
  const TransferException(this.error);

  final TransferError error;
}

class TransferResult {
  const TransferResult({
    required this.added,
    required this.updated,
    this.cardsAdded = 0,
    this.expensesAdded = 0,
    this.expensesUpdated = 0,
    this.tripsAdded = 0,
    this.tripsUpdated = 0,
    this.remindersAdded = 0,
    this.remindersUpdated = 0,
    this.documentsAdded = 0,
    this.documentsUpdated = 0,
  });

  final int added;
  final int updated;
  final int cardsAdded;
  final int expensesAdded;
  final int expensesUpdated;
  final int tripsAdded;
  final int tripsUpdated;
  final int remindersAdded;
  final int remindersUpdated;
  final int documentsAdded;
  final int documentsUpdated;

  bool get isEmpty =>
      added == 0 &&
      updated == 0 &&
      cardsAdded == 0 &&
      expensesAdded == 0 &&
      expensesUpdated == 0 &&
      tripsAdded == 0 &&
      tripsUpdated == 0 &&
      remindersAdded == 0 &&
      remindersUpdated == 0 &&
      documentsAdded == 0 &&
      documentsUpdated == 0;
}

class TransferService {
  const TransferService(this._db);

  static const extension = '.pocket';
  static const minPasswordLength = 8;

  final PocketDatabase _db;

  static String fileNameFor(DateTime date, {bool backup = false}) {
    String two(int v) => v.toString().padLeft(2, '0');
    final kind = backup ? 'respaldo-' : '';
    return 'Pocket-$kind${date.year}-${two(date.month)}-${two(date.day)}'
        '$extension';
  }

  Future<File> export(
    Directory directory,
    String password, {
    bool backup = false,
  }) async {
    if (await directory.exists()) await directory.delete(recursive: true);
    await directory.create(recursive: true);
    final file = File(
      p.join(directory.path, fileNameFor(DateTime.now(), backup: backup)),
    );
    await _attach(file, password);
    try {
      await _db.customSelect("SELECT sqlcipher_export('transfer')").get();
      await _db.customStatement('PRAGMA transfer.secure_delete = ON');
      await _db.customStatement(
        'DELETE FROM transfer.password_history WHERE entry_id IN ('
        'SELECT id FROM transfer.personal_passwords '
        'WHERE deleted_at IS NOT NULL)',
      );
      await _db.customStatement(
        'DELETE FROM transfer.personal_passwords WHERE deleted_at IS NOT NULL',
      );
      await _db.customStatement(
        'PRAGMA transfer.user_version = ${_db.schemaVersion}',
      );
    } finally {
      await _detach();
    }
    return file;
  }

  Future<TransferResult> import(File file, String password) async {
    try {
      try {
        await _attach(file, password);
        await _db
            .customSelect('SELECT count(*) FROM transfer.sqlite_master')
            .get();
      } catch (_) {
        throw const TransferException(TransferError.wrongPassword);
      }
      final tables = await _db
          .customSelect(
            "SELECT name FROM transfer.sqlite_master WHERE type = 'table'",
          )
          .map((row) => row.read<String>('name'))
          .get();
      if (!tables.contains('personal_passwords')) {
        throw const TransferException(TransferError.notPocketFile);
      }
      final version = await _db
          .customSelect('PRAGMA transfer.user_version')
          .map((row) => row.data.values.first as int)
          .getSingle();
      if (version > _db.schemaVersion) {
        throw const TransferException(TransferError.newerVersion);
      }
      return await _db.transaction(() async {
        final added = await _db
            .customSelect(
              'SELECT count(*) AS c FROM transfer.personal_passwords t '
              'WHERE NOT EXISTS (SELECT 1 FROM main.personal_passwords m '
              'WHERE m.id = t.id)',
            )
            .map((row) => row.read<int>('c'))
            .getSingle();
        final columns = await _db
            .customSelect('PRAGMA transfer.table_info(personal_passwords)')
            .map((row) => row.read<String>('name'))
            .get();
        String column(String name, String fallback) =>
            columns.contains(name) ? name : fallback;
        final changed = await _db.customUpdate(
          'INSERT INTO main.personal_passwords '
          '(id, title, username, password, website, notes, created_at, '
          'updated_at, icon, category, favorite, copy_count, last_used_at, '
          'vault) '
          'SELECT id, title, username, password, website, notes, created_at, '
          'updated_at, ${column('icon', 'NULL')}, '
          '${column('category', 'NULL')}, ${column('favorite', '0')}, '
          '${column('copy_count', '0')}, ${column('last_used_at', 'NULL')}, '
          "${column('vault', "'personal'")} "
          'FROM transfer.personal_passwords WHERE true '
          'ON CONFLICT(id) DO UPDATE SET '
          'title = excluded.title, username = excluded.username, '
          'password = excluded.password, website = excluded.website, '
          'notes = excluded.notes, updated_at = excluded.updated_at, '
          'icon = excluded.icon, category = excluded.category, '
          'vault = excluded.vault, deleted_at = NULL '
          'WHERE excluded.updated_at > main.personal_passwords.updated_at',
          updates: {_db.personalPasswords},
          updateKind: UpdateKind.update,
        );
        if (columns.contains('copy_count')) {
          await _db.customUpdate(
            'UPDATE main.personal_passwords AS m SET '
            'favorite = max(m.favorite, t.favorite), '
            'copy_count = max(m.copy_count, t.copy_count), '
            'last_used_at = max(coalesce(m.last_used_at, 0), '
            'coalesce(t.last_used_at, 0)) '
            'FROM transfer.personal_passwords AS t WHERE t.id = m.id',
            updates: {_db.personalPasswords},
            updateKind: UpdateKind.update,
          );
          await _db.customUpdate(
            'UPDATE main.personal_passwords SET last_used_at = NULL '
            'WHERE last_used_at = 0',
            updates: {_db.personalPasswords},
            updateKind: UpdateKind.update,
          );
        }
        if (tables.contains('password_history')) {
          await _db.customUpdate(
            'INSERT INTO main.password_history '
            '(entry_id, field, old_value, changed_at) '
            'SELECT entry_id, field, old_value, changed_at '
            'FROM transfer.password_history t WHERE NOT EXISTS ('
            'SELECT 1 FROM main.password_history h '
            'WHERE h.entry_id = t.entry_id AND h.field = t.field '
            'AND h.old_value = t.old_value AND h.changed_at = t.changed_at)',
            updates: {_db.passwordHistory},
            updateKind: UpdateKind.insert,
          );
        }
        var cardsAdded = 0;
        var expensesAdded = 0;
        var expensesChanged = 0;
        if (tables.contains('payment_cards')) {
          cardsAdded = await _countNew('payment_cards');
          final cardColumns = await _columnsOf('payment_cards');
          await _merge('payment_cards', [
            'id',
            'name',
            'bank',
            'last_digits',
            'kind',
            'color',
            'cutoff_day',
            'payment_day',
            'monthly_budget',
            if (cardColumns.contains('payment_alert')) 'payment_alert',
            'created_at',
            'updated_at',
          ], _db.paymentCards);
        }
        if (tables.contains('card_expenses')) {
          expensesAdded = await _countNew('card_expenses');
          final expenseColumns = await _columnsOf('card_expenses');
          expensesChanged = await _merge('card_expenses', [
            'id',
            'card_id',
            'amount',
            'description',
            'category',
            'spent_at',
            'installments',
            'notes',
            if (expenseColumns.contains('subscription_id')) 'subscription_id',
            'created_at',
            'updated_at',
          ], _db.cardExpenses);
        }
        if (tables.contains('subscriptions')) {
          await _merge('subscriptions', const [
            'id',
            'card_id',
            'name',
            'amount',
            'category',
            'charge_day',
            'first_charge_at',
            'charged_through',
            'active',
            'created_at',
            'updated_at',
          ], _db.subscriptions);
        }
        var tripsAdded = 0;
        var tripsChanged = 0;
        if (tables.contains('trips')) {
          tripsAdded = await _countNew('trips');
          tripsChanged = await _merge('trips', const [
            'id',
            'name',
            'kind',
            'start_date',
            'end_date',
            'notes',
            'created_at',
            'updated_at',
          ], _db.trips);
        }
        if (tables.contains('trip_plans')) {
          await _merge('trip_plans', const [
            'id',
            'trip_id',
            'kind',
            'title',
            'starts_at',
            'all_day',
            'place',
            'confirmation',
            'notes',
            'created_at',
            'updated_at',
          ], _db.tripPlans);
        }
        if (tables.contains('packing_items')) {
          await _merge('packing_items', const [
            'id',
            'trip_id',
            'label',
            'packed',
            'created_at',
            'updated_at',
          ], _db.packingItems);
        }
        var remindersAdded = 0;
        var remindersChanged = 0;
        if (tables.contains('reminders')) {
          final reminderColumns = await _columnsOf('reminders');
          remindersAdded = await _countNew('reminders');
          remindersChanged = await _merge('reminders', [
            'id',
            'title',
            'kind',
            'starts_at',
            'repeat',
            'advance_days',
            'knows_year',
            'enabled',
            'done_at',
            'notes',
            if (reminderColumns.contains('document_id')) 'document_id',
            if (reminderColumns.contains('card_id')) 'card_id',
            'created_at',
            'updated_at',
          ], _db.reminders);
        }
        var documentsAdded = 0;
        var documentsChanged = 0;
        if (tables.contains('documents')) {
          documentsAdded = await _countNew('documents');
          const newer =
              'SELECT t.id FROM transfer.documents t '
              'LEFT JOIN main.documents m ON m.id = t.id '
              'WHERE m.id IS NULL OR t.updated_at > m.updated_at';
          if (tables.contains('document_photos')) {
            await _db.customUpdate(
              'DELETE FROM main.document_photos '
              'WHERE document_id IN ($newer)',
              updates: {_db.documentPhotos},
              updateKind: UpdateKind.delete,
            );
            await _db.customUpdate(
              'INSERT OR REPLACE INTO main.document_photos '
              '(id, document_id, image, position, created_at, updated_at) '
              'SELECT id, document_id, image, position, created_at, '
              'updated_at FROM transfer.document_photos '
              'WHERE document_id IN ($newer)',
              updates: {_db.documentPhotos},
              updateKind: UpdateKind.insert,
            );
          }
          if (tables.contains('reminders') &&
              (await _columnsOf('reminders')).contains('document_id')) {
            await _db.customUpdate(
              'DELETE FROM main.reminders WHERE document_id IN ($newer) '
              'AND id NOT IN (SELECT id FROM transfer.reminders)',
              updates: {_db.reminders},
              updateKind: UpdateKind.delete,
            );
          }
          documentsChanged = await _merge('documents', const [
            'id',
            'kind',
            'title',
            'holder',
            'number',
            'issued_at',
            'expires_at',
            'alert_days',
            'notes',
            'created_at',
            'updated_at',
          ], _db.documents);
        }
        return TransferResult(
          added: added,
          updated: changed - added,
          cardsAdded: cardsAdded,
          expensesAdded: expensesAdded,
          expensesUpdated: expensesChanged - expensesAdded,
          tripsAdded: tripsAdded,
          tripsUpdated: tripsChanged - tripsAdded,
          remindersAdded: remindersAdded,
          remindersUpdated: remindersChanged - remindersAdded,
          documentsAdded: documentsAdded,
          documentsUpdated: documentsChanged - documentsAdded,
        );
      });
    } finally {
      await _detach();
    }
  }

  Future<List<String>> _columnsOf(String table) => _db
      .customSelect('PRAGMA transfer.table_info($table)')
      .map((row) => row.read<String>('name'))
      .get();

  Future<int> _countNew(String table) => _db
      .customSelect(
        'SELECT count(*) AS c FROM transfer.$table t '
        'WHERE NOT EXISTS (SELECT 1 FROM main.$table m WHERE m.id = t.id)',
      )
      .map((row) => row.read<int>('c'))
      .getSingle();

  Future<int> _merge(
    String table,
    List<String> columns,
    TableInfo<Table, dynamic> target,
  ) {
    final list = columns.join(', ');
    final updates = columns
        .where((c) => c != 'id' && c != 'created_at')
        .map((c) => '$c = excluded.$c')
        .join(', ');
    return _db.customUpdate(
      'INSERT INTO main.$table ($list) '
      'SELECT $list FROM transfer.$table WHERE true '
      'ON CONFLICT(id) DO UPDATE SET $updates '
      'WHERE excluded.updated_at > main.$table.updated_at',
      updates: {target},
      updateKind: UpdateKind.update,
    );
  }

  Future<void> _attach(File file, String password) => _db.customStatement(
    'ATTACH DATABASE ? AS transfer KEY ?',
    [file.path, password],
  );

  Future<void> _detach() async {
    try {
      await _db.customStatement('DETACH DATABASE transfer');
    } catch (_) {}
  }
}
