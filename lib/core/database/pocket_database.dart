import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/passwords/password_category.dart';
import '../../features/passwords/password_entry.dart';
import '../../features/passwords/password_vault.dart';
import '../storage/secure_store.dart';

part 'pocket_database.g.dart';

@UseRowClass(PasswordEntry)
@TableIndex(name: 'personal_passwords_title', columns: {#title})
class PersonalPasswords extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get username => text().withDefault(const Constant(''))();
  TextColumn get password => text()();
  TextColumn get website => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BlobColumn get icon => blob().nullable()();
  TextColumn get category => textEnum<PasswordCategory>().nullable()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  IntColumn get copyCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get vault => textEnum<PasswordVault>().withDefault(
    Constant(PasswordVault.personal.name),
  )();

  @override
  Set<Column> get primaryKey => {id};
}

enum PasswordField { username, password }

@DataClassName('PasswordChange')
@TableIndex(name: 'password_history_entry', columns: {#entryId, #changedAt})
class PasswordHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entryId => text()();
  TextColumn get field => textEnum<PasswordField>()();
  TextColumn get oldValue => text()();
  DateTimeColumn get changedAt => dateTime()();
}

@DriftDatabase(tables: [PersonalPasswords, PasswordHistory])
class PocketDatabase extends _$PocketDatabase {
  PocketDatabase(super.e);

  factory PocketDatabase.encrypted({SecureStore store = const SecureStore()}) {
    return PocketDatabase(
      LazyDatabase(() async {
        final key = await store.databaseKey();
        final directory = await getApplicationSupportDirectory();
        final file = File(p.join(directory.path, fileName));
        return NativeDatabase.createInBackground(
          file,
          setup: (database) {
            final cipher = database.select('PRAGMA cipher_version');
            if (cipher.isEmpty) {
              throw StateError('SQLCipher is not available');
            }
            database.execute("PRAGMA key = \"x'$key'\"");
            database.select('SELECT count(*) FROM sqlite_master');
          },
        );
      }),
    );
  }

  static const fileName = 'pocket.db';

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(passwordHistory);
        await m.createIndex(passwordHistoryEntry);
      }
      if (from < 3) {
        await m.addColumn(personalPasswords, personalPasswords.icon);
      }
      if (from < 4) {
        await m.addColumn(personalPasswords, personalPasswords.category);
        await m.addColumn(personalPasswords, personalPasswords.favorite);
        await m.addColumn(personalPasswords, personalPasswords.copyCount);
        await m.addColumn(personalPasswords, personalPasswords.lastUsedAt);
      }
      if (from < 5) {
        await m.addColumn(personalPasswords, personalPasswords.deletedAt);
      }
      if (from < 6) {
        await m.addColumn(personalPasswords, personalPasswords.vault);
      }
    },
  );
}
