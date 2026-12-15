import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/documents/document_style.dart';
import '../../features/expenses/card_style.dart';
import '../../features/expenses/expense_category.dart';
import '../../features/passwords/password_category.dart';
import '../../features/passwords/password_entry.dart';
import '../../features/passwords/password_vault.dart';
import '../../features/reminders/reminder_style.dart';
import '../../features/trips/trip_style.dart';
import '../platform/device_channel.dart';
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

@DataClassName('PaymentCard')
class PaymentCards extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get bank => text().withDefault(const Constant(''))();
  TextColumn get lastDigits => text().withDefault(const Constant(''))();
  TextColumn get kind => textEnum<CardKind>()();
  TextColumn get color => textEnum<CardColor>()();
  IntColumn get cutoffDay => integer().nullable()();
  IntColumn get paymentDay => integer().nullable()();
  IntColumn get monthlyBudget => integer().nullable()();
  BoolColumn get paymentAlert => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CardExpense')
@TableIndex(name: 'card_expenses_card', columns: {#cardId, #spentAt})
class CardExpenses extends Table {
  TextColumn get id => text()();
  TextColumn get cardId => text()();
  IntColumn get amount => integer()();
  TextColumn get description => text()();
  TextColumn get category => textEnum<ExpenseCategory>()();
  DateTimeColumn get spentAt => dateTime()();
  IntColumn get installments => integer().withDefault(const Constant(1))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get subscriptionId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Subscription')
class Subscriptions extends Table {
  TextColumn get id => text()();
  TextColumn get cardId => text()();
  TextColumn get name => text()();
  IntColumn get amount => integer()();
  TextColumn get category => textEnum<ExpenseCategory>()();
  IntColumn get chargeDay => integer()();
  DateTimeColumn get firstChargeAt => dateTime()();
  DateTimeColumn get chargedThrough => dateTime().nullable()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Trip')
class Trips extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get kind => textEnum<TripKind>()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TripPlan')
@TableIndex(name: 'trip_plans_trip', columns: {#tripId, #startsAt})
class TripPlans extends Table {
  TextColumn get id => text()();
  TextColumn get tripId => text()();
  TextColumn get kind => textEnum<PlanKind>()();
  TextColumn get title => text()();
  DateTimeColumn get startsAt => dateTime()();
  BoolColumn get allDay => boolean().withDefault(const Constant(false))();
  TextColumn get place => text().withDefault(const Constant(''))();
  TextColumn get confirmation => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PackingItem')
@TableIndex(name: 'packing_items_trip', columns: {#tripId})
class PackingItems extends Table {
  TextColumn get id => text()();
  TextColumn get tripId => text()();
  TextColumn get label => text()();
  BoolColumn get packed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Reminder')
class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get kind => textEnum<ReminderKind>()();
  DateTimeColumn get startsAt => dateTime()();
  TextColumn get repeat => textEnum<ReminderRepeat>()();
  TextColumn get advanceDays => text().withDefault(const Constant('0'))();
  BoolColumn get knowsYear => boolean().withDefault(const Constant(true))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get doneAt => dateTime().nullable()();
  TextColumn get documentId => text().nullable()();
  TextColumn get cardId => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PocketDocument')
class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get kind => textEnum<DocumentKind>()();
  TextColumn get title => text()();
  TextColumn get holder => text().withDefault(const Constant(''))();
  TextColumn get number => text().withDefault(const Constant(''))();
  DateTimeColumn get issuedAt => dateTime().nullable()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  TextColumn get alertDays => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DocumentPhoto')
@TableIndex(name: 'document_photos_document', columns: {#documentId})
class DocumentPhotos extends Table {
  TextColumn get id => text()();
  TextColumn get documentId => text()();
  BlobColumn get image => blob()();
  IntColumn get position => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    PersonalPasswords,
    PasswordHistory,
    PaymentCards,
    CardExpenses,
    Trips,
    TripPlans,
    PackingItems,
    Reminders,
    Documents,
    DocumentPhotos,
    Subscriptions,
  ],
)
class PocketDatabase extends _$PocketDatabase {
  PocketDatabase(super.e);

  factory PocketDatabase.encrypted({SecureStore store = const SecureStore()}) {
    return PocketDatabase(
      LazyDatabase(() async {
        final key = await store.databaseKey();
        final directory = await getApplicationSupportDirectory();
        await DeviceChannel.excludeFromBackup(directory.path);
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

  Stream<int> watchSavedCount() => customSelect(
    'SELECT (SELECT count(*) FROM personal_passwords '
    'WHERE deleted_at IS NULL) + (SELECT count(*) FROM payment_cards) + '
    '(SELECT count(*) FROM trips) + (SELECT count(*) FROM reminders) + '
    '(SELECT count(*) FROM documents) AS c',
    readsFrom: {personalPasswords, paymentCards, trips, reminders, documents},
  ).map((row) => row.read<int>('c')).watchSingle();

  @override
  int get schemaVersion => 11;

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
      if (from < 7) {
        await m.createTable(paymentCards);
        await m.createTable(cardExpenses);
        await m.createIndex(cardExpensesCard);
      }
      if (from < 8) {
        await m.createTable(trips);
        await m.createTable(tripPlans);
        await m.createTable(packingItems);
        await m.createIndex(tripPlansTrip);
        await m.createIndex(packingItemsTrip);
      }
      if (from < 9) {
        await m.createTable(reminders);
      }
      if (from < 10) {
        if (from >= 9) {
          await m.addColumn(reminders, reminders.documentId);
        }
        await m.createTable(documents);
        await m.createTable(documentPhotos);
        await m.createIndex(documentPhotosDocument);
      }
      if (from < 11) {
        if (from >= 7) {
          await m.addColumn(paymentCards, paymentCards.paymentAlert);
          await m.addColumn(cardExpenses, cardExpenses.subscriptionId);
        }
        if (from >= 9) {
          await m.addColumn(reminders, reminders.cardId);
        }
        await m.createTable(subscriptions);
      }
    },
  );
}
