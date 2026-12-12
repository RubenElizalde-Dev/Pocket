import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/passwords/password_entry.dart';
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

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [PersonalPasswords])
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
  int get schemaVersion => 1;
}
