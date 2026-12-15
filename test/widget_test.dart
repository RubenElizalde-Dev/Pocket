import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pocket/core/database/pocket_database.dart';
import 'package:pocket/core/net/icon_finder.dart';
import 'package:pocket/core/security/app_lock.dart';
import 'package:pocket/core/security/authenticator.dart';
import 'package:pocket/core/storage/app_preferences.dart';
import 'package:pocket/core/utils/money.dart';
import 'package:pocket/core/utils/website_link.dart';
import 'package:pocket/core/widgets/pocket_logo.dart';
import 'package:pocket/features/documents/document_repository.dart';
import 'package:pocket/features/documents/document_style.dart';
import 'package:pocket/features/expenses/card_style.dart';
import 'package:pocket/features/expenses/expense_category.dart';
import 'package:pocket/features/expenses/expense_repository.dart';
import 'package:pocket/features/home/home_screen.dart';
import 'package:pocket/features/passwords/password_category.dart';
import 'package:pocket/features/passwords/password_entry.dart';
import 'package:pocket/features/passwords/password_generator.dart';
import 'package:pocket/features/passwords/password_health.dart';
import 'package:pocket/features/passwords/password_strength.dart';
import 'package:pocket/features/passwords/password_vault.dart';
import 'package:pocket/features/passwords/password_repository.dart';
import 'package:pocket/features/passwords/passwords_screen.dart';
import 'package:pocket/features/privacy/privacy_intro_screen.dart';
import 'package:pocket/features/splash/splash_screen.dart';
import 'package:pocket/features/reminders/reminder_messages.dart';
import 'package:pocket/features/reminders/reminder_repository.dart';
import 'package:pocket/features/reminders/reminder_style.dart';
import 'package:pocket/features/transfer/transfer_service.dart';
import 'package:pocket/features/trips/trip_repository.dart';
import 'package:pocket/features/trips/trip_style.dart';
import 'package:pocket/features/search/global_search.dart';
import 'package:pocket/main.dart';

Future<AppPreferences> _preferences(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  FlutterSecureStorage.setMockInitialValues({});
  return AppPreferences.load();
}

late PocketDatabase _database;

class _FakeAuthenticator implements Authenticator {
  _FakeAuthenticator({this.available = false});

  final bool available;
  final results = <AuthResult>[];
  int calls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<AuthResult> authenticate() async {
    calls++;
    return results.isEmpty ? AuthResult.failed : results.removeAt(0);
  }
}

Widget _app(AppPreferences preferences, {Authenticator? authenticator}) =>
    PocketApp(
      preferences: preferences,
      database: _database,
      authenticator: authenticator ?? _FakeAuthenticator(),
    );

Future<void> _finishSplash(WidgetTester tester) async {
  await tester.pump(SplashScreen.displayDuration);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    _database = PocketDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });

  tearDown(() => _database.close());

  testWidgets('Splash shows logo and name', (tester) async {
    await tester.pumpWidget(_app(await _preferences({})));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(PocketLogo), findsOneWidget);
    expect(find.text('Pocket'), findsOneWidget);

    await _finishSplash(tester);
  });

  testWidgets('First launch shows privacy intro, then home', (tester) async {
    final preferences = await _preferences({});
    await tester.pumpWidget(_app(preferences));
    await _finishSplash(tester);

    expect(find.byType(PrivacyIntroScreen), findsOneWidget);
    expect(find.text('Tus datos se quedan contigo'), findsOneWidget);
    expect(preferences.privacyIntroSeen, isFalse);

    await tester.tap(find.text('¡Entendido!'));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyIntroScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(preferences.privacyIntroSeen, isTrue);
  });

  testWidgets('Later launches skip privacy intro', (tester) async {
    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(_app(preferences));
    await _finishSplash(tester);

    expect(find.byType(PrivacyIntroScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Home lists personal passwords and opens it', (tester) async {
    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(_app(preferences));
    await _finishSplash(tester);

    expect(HomeScreen.features, hasLength(6));
    expect(HomeScreen.features.last.title, 'Documentos');
    expect(find.text('Contraseñas personales'), findsOneWidget);
    expect(find.text('Contraseñas de trabajo'), findsOneWidget);
    expect(find.text('Gastos por tarjeta'), findsOneWidget);
    expect(find.text('Próximos viajes'), findsOneWidget);
    expect(find.text('Recordatorios'), findsOneWidget);

    await tester.tap(find.text('Contraseñas personales'));
    await tester.pumpAndSettle();

    expect(find.byType(PasswordsScreen), findsOneWidget);
    expect(find.text('Aún no tienes contraseñas'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Saves a personal password and keeps it', (tester) async {
    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(_app(preferences));
    await _finishSplash(tester);

    await tester.tap(find.text('Contraseñas personales'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agregar contraseña'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Ponle un nombre'), findsOneWidget);
    expect(find.text('Escribe la contraseña'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre'),
      'Netflix',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Usuario o correo'),
      'yo@correo.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña'),
      'S3cret!pass',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Netflix'), findsOneWidget);
    expect(find.text('Buscar por nombre, usuario o sitio'), findsOneWidget);
    expect(find.text('yo@correo.com'), findsOneWidget);
    expect(find.text('S3cret!pass'), findsNothing);

    final stored = await _database.select(_database.personalPasswords).get();
    expect(stored.single.title, 'Netflix');
    expect(stored.single.password, 'S3cret!pass');
  });

  test('Editing username or password keeps a history', () async {
    final repository = PasswordRepository(_database);
    final original = PasswordEntry.create(
      title: 'Gmail',
      username: 'viejo@correo.com',
      password: 'Primera1!',
      website: '',
      notes: '',
    );
    await repository.save(original);
    expect(await repository.watchHistory(original.id).first, isEmpty);

    await repository.save(original.copyWith(notes: 'Solo notas'));
    expect(await repository.watchHistory(original.id).first, isEmpty);

    await repository.save(
      original.copyWith(username: 'nuevo@correo.com', password: 'Segunda2!'),
    );
    final history = await repository.watchHistory(original.id).first;
    expect(history.map((c) => (c.field, c.oldValue)), [
      (PasswordField.password, 'Primera1!'),
      (PasswordField.username, 'viejo@correo.com'),
    ]);

    await repository.moveToTrash(original.id);
    expect(await repository.watchHistory(original.id).first, hasLength(2));
    await repository.deleteForever(original.id);
    expect(await repository.watchHistory(original.id).first, isEmpty);
  });

  testWidgets('App locks after splash and unlocks with the device', (
    tester,
  ) async {
    final auth = _FakeAuthenticator(available: true)
      ..results.addAll([AuthResult.failed, AuthResult.success]);
    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(_app(preferences, authenticator: auth));
    await _finishSplash(tester);

    expect(find.byType(LockScreen), findsOneWidget);
    expect(
      find.text('No se pudo verificar. Intenta de nuevo.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Desbloquear'));
    await tester.pumpAndSettle();

    expect(auth.calls, 2);
    expect(find.byType(LockScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(find.byType(LockScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('First launch shows privacy intro before asking to unlock', (
    tester,
  ) async {
    final auth = _FakeAuthenticator(available: true)
      ..results.add(AuthResult.success);
    await tester.pumpWidget(_app(await _preferences({}), authenticator: auth));
    await _finishSplash(tester);

    expect(find.byType(PrivacyIntroScreen), findsOneWidget);
    expect(find.byType(LockScreen), findsNothing);
    expect(auth.calls, 0);

    await tester.tap(find.text('¡Entendido!'));
    await tester.pumpAndSettle();

    expect(auth.calls, 1);
    expect(find.byType(LockScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('App does not lock when the phone has no screen lock', (
    tester,
  ) async {
    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(_app(preferences));
    await _finishSplash(tester);

    expect(find.byType(LockScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  test('Transfer file moves passwords and history to another phone', () async {
    PocketDatabase memory() => PocketDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final source = memory();
    final target = memory();
    final temp = Directory.systemTemp.createTempSync('pocket_transfer');
    addTearDown(() async {
      await source.close();
      await target.close();
      temp.deleteSync(recursive: true);
    });

    final from = PasswordRepository(source);
    final gmail = PasswordEntry.create(
      title: 'Gmail',
      username: 'yo@gmail.com',
      password: 'Vieja1!',
      website: '',
      notes: '',
    );
    final netflix = PasswordEntry.create(
      title: 'Netflix',
      username: '',
      password: 'Netflix1!',
      website: '',
      notes: '',
    );
    await PasswordRepository(target).save(gmail);
    await from.save(gmail);
    await from.save(netflix);
    await Future<void>.delayed(const Duration(seconds: 1));
    await from.save(gmail.copyWith(password: 'Nueva2!'));
    await from.setFavorite(gmail.id, true);
    await from.recordCopy(gmail.id);
    final borrada = PasswordEntry.create(
      title: 'Borrada',
      username: '',
      password: 'Borrada-Secreta9!',
      website: '',
      notes: '',
    );
    await from.save(borrada);
    await from.moveToTrash(borrada.id);
    final vpn = PasswordEntry.create(
      title: 'VPN',
      username: 'empleado',
      password: 'Vpn-Trabajo7!',
      website: '',
      notes: '',
    );
    await PasswordRepository(source, vault: PasswordVault.work).save(vpn);

    final file = await TransferService(source)
        .export(Directory('${temp.path}/out'), 'clave-segura');
    expect(file.path, endsWith('.pocket'));
    expect(
      String.fromCharCodes(file.readAsBytesSync()),
      isNot(contains('Nueva2!')),
    );

    await expectLater(
      TransferService(target).import(file, 'otra-clave'),
      throwsA(
        isA<TransferException>().having(
          (e) => e.error,
          'error',
          TransferError.wrongPassword,
        ),
      ),
    );

    final result = await TransferService(target).import(file, 'clave-segura');
    expect(result.added, 2);
    final work = await PasswordRepository(
      target,
      vault: PasswordVault.work,
    ).watch().first;
    expect(work.single.title, 'VPN');
    expect(work.single.vault, PasswordVault.work);
    expect(result.updated, 1);

    final to = PasswordRepository(target);
    final entries = await to.watch().first;
    expect(entries.map((e) => (e.title, e.password)), [
      ('Gmail', 'Nueva2!'),
      ('Netflix', 'Netflix1!'),
    ]);
    final history = await to.watchHistory(gmail.id).first;
    expect(history.single.oldValue, 'Vieja1!');
    expect(entries.first.favorite, isTrue);
    expect(entries.first.copyCount, 1);
    expect(entries.first.lastUsedAt, isNotNull);
    expect(entries.last.lastUsedAt, isNull);

    final again = await TransferService(target).import(file, 'clave-segura');
    expect(again.added, 0);
    expect(again.updated, 0);
    expect(await to.watchHistory(gmail.id).first, hasLength(1));
  });

  test('Favorites, categories and sorting by use', () async {
    final repo = PasswordRepository(_database);
    PasswordEntry make(String title, PasswordCategory? category) =>
        PasswordEntry.create(
          title: title,
          username: '',
          password: '$title-Clave1!',
          website: '',
          notes: '',
          category: category,
        );
    final bbva = make('BBVA', PasswordCategory.banking);
    final gmail = make('Gmail', PasswordCategory.email);
    final netflix = make('Netflix', PasswordCategory.entertainment);
    final zoom = make('Zoom', null);
    for (final e in [bbva, gmail, netflix, zoom]) {
      await repo.save(e);
    }

    await repo.recordCopy(netflix.id);
    await repo.recordCopy(netflix.id);
    await repo.recordCopy(gmail.id);
    await repo.setFavorite(zoom.id, true);

    Future<List<String>> titles({
      PasswordFilter filter = const PasswordFilter.all(),
      PasswordSort sort = PasswordSort.name,
    }) async => [
      for (final e in await repo.watch(filter: filter, sort: sort).first)
        e.title,
    ];

    expect(await titles(), ['Zoom', 'BBVA', 'Gmail', 'Netflix']);
    expect(await titles(sort: PasswordSort.mostCopied), [
      'Zoom',
      'Netflix',
      'Gmail',
      'BBVA',
    ]);
    expect(await titles(filter: const PasswordFilter.favorites()), ['Zoom']);
    expect(
      await titles(
        filter: const PasswordFilter.category(PasswordCategory.banking),
      ),
      ['BBVA'],
    );
    expect(await repo.watchUsedCategories().first, {
      PasswordCategory.banking,
      PasswordCategory.email,
      PasswordCategory.entertainment,
    });
    expect(await repo.watchHasFavorites().first, isTrue);

    final stored = (await repo.watch().first).firstWhere(
      (e) => e.id == netflix.id,
    );
    expect(stored.copyCount, 2);
    await repo.save(stored.copyWith(password: 'Otra-Clave2!'));
    final edited = (await repo.watch().first).firstWhere(
      (e) => e.id == netflix.id,
    );
    expect(edited.copyCount, 2);
    expect(edited.category, PasswordCategory.entertainment);

    expect(
      PasswordCategory.suggest('Netflix', ''),
      PasswordCategory.entertainment,
    );
    expect(PasswordCategory.suggest('Mi BBVA', ''), PasswordCategory.banking);
    expect(
      PasswordCategory.suggest('Correo', 'outlook.com'),
      PasswordCategory.email,
    );
    expect(PasswordCategory.suggest('Instagram', ''), PasswordCategory.social);
    expect(PasswordCategory.suggest('Casa', ''), isNull);
  });

  test('Work and personal passwords stay separate', () async {
    final personal = PasswordRepository(_database);
    final work = PasswordRepository(_database, vault: PasswordVault.work);
    PasswordEntry make(String title) => PasswordEntry.create(
      title: title,
      username: '',
      password: '$title-Clave1!',
      website: '',
      notes: '',
    );
    final gmail = make('Gmail');
    final jira = make('Jira');
    final vpn = make('VPN');
    await personal.save(gmail);
    await work.save(jira);
    await work.save(vpn);

    expect((await personal.watch().first).map((e) => e.title), ['Gmail']);
    expect((await work.watch().first).map((e) => e.title), ['Jira', 'VPN']);
    expect((await work.watch(query: 'gm').first), isEmpty);

    final stored = (await work.watch().first).first;
    await work.save(stored.copyWith(password: 'Otra-Clave2!'));
    expect((await work.watch().first).first.vault, PasswordVault.work);

    await work.setFavorite(vpn.id, true);
    expect(await personal.watchHasFavorites().first, isFalse);
    expect(await work.watchHasFavorites().first, isTrue);

    await work.moveToTrash(jira.id);
    await personal.moveToTrash(gmail.id);
    expect(await work.watchTrashCount().first, 1);
    expect(await personal.watchTrashCount().first, 1);
    await work.emptyTrash();
    expect(await personal.watchTrashCount().first, 1);
    expect(await work.watchTrashCount().first, 0);
  });

  test('Trash keeps deleted passwords for 30 days', () async {
    final repo = PasswordRepository(_database);
    PasswordEntry make(String title) => PasswordEntry.create(
      title: title,
      username: '',
      password: '$title-Clave1!',
      website: '',
      notes: '',
    );
    final bbva = make('BBVA');
    final gmail = make('Gmail');
    final viejo = make('Viejo');
    for (final e in [bbva, gmail, viejo]) {
      await repo.save(e);
    }
    await repo.save(gmail.copyWith(password: 'Nueva-Clave2!'));

    await repo.moveToTrash(gmail.id);
    await repo.moveToTrash(viejo.id);
    expect((await repo.watch().first).map((e) => e.title), ['BBVA']);
    expect(await repo.watchTrashCount().first, 2);
    expect((await repo.watchTrash().first).first.deletedAt, isNotNull);

    await repo.restore(gmail.id);
    expect((await repo.watch().first).map((e) => e.title), ['BBVA', 'Gmail']);
    expect(await repo.watchHistory(gmail.id).first, hasLength(1));

    await repo.purgeExpired(DateTime.now().add(const Duration(days: 29)));
    expect(await repo.watchTrashCount().first, 1);
    await repo.purgeExpired(DateTime.now().add(const Duration(days: 31)));
    expect(await repo.watchTrashCount().first, 0);

    await repo.deleteForever(bbva.id);
    expect(await repo.watch().first, hasLength(2));

    await repo.moveToTrash(bbva.id);
    await repo.moveToTrash(gmail.id);
    await repo.emptyTrash();
    expect(await repo.watchTrashCount().first, 0);
    expect(await repo.watch().first, isEmpty);
    expect(await repo.watchHistory(gmail.id).first, isEmpty);
  });

  test('Backup reminder follows the chosen frequency', () async {
    final preferences = await _preferences({});
    final now = DateTime.now();
    expect(preferences.backupReminderDays, 30);
    expect(preferences.backupReminderDue(now), isTrue);

    await preferences.setLastBackupAt(now.subtract(const Duration(days: 10)));
    expect(preferences.backupReminderDue(now), isFalse);
    await preferences.setBackupReminderDays(7);
    expect(preferences.backupReminderDue(now), isTrue);

    await preferences.snoozeBackupReminder(const Duration(days: 7));
    expect(preferences.backupReminderDue(now), isFalse);
    expect(
      preferences.backupReminderDue(now.add(const Duration(days: 8))),
      isTrue,
    );

    await preferences.setBackupReminderDays(0);
    expect(
      preferences.backupReminderDue(now.add(const Duration(days: 400))),
      isFalse,
    );

    expect(
      TransferService.fileNameFor(DateTime(2026, 3, 5), backup: true),
      'Pocket-respaldo-2026-03-05.pocket',
    );
    expect(
      TransferService.fileNameFor(DateTime(2026, 3, 5)),
      'Pocket-2026-03-05.pocket',
    );
  });

  test('Website links open only real web addresses', () {
    expect(websiteUri('netflix.com').toString(), 'https://netflix.com');
    expect(
      websiteUri('https://www.bbva.mx/personas').toString(),
      'https://www.bbva.mx/personas',
    );
    expect(websiteUri('http://router.local.lan')?.scheme, 'http');
    expect(websiteUri(''), isNull);
    expect(websiteUri('mi banco'), isNull);
    expect(websiteUri('localhost'), isNull);
    expect(websiteUri('javascript:alert(1)'), isNull);
    expect(websiteUri('file:///etc/passwd'), isNull);
  });

  test('Icon finder picks the right places to look', () {
    expect(IconFinder.domainFrom('https://www.Netflix.com/mx'), 'netflix.com');
    expect(IconFinder.domainFrom('bancoazteca.com.mx'), 'bancoazteca.com.mx');
    expect(IconFinder.domainFrom('hola'), isNull);
    expect(IconFinder.normalize('Mercado Libre'), 'mercadolibre');
    expect(IconFinder.normalize('Teléfono'), 'telefono');

    expect(IconFinder.domainsFor(title: 'Parsec', website: ''), [
      'parsec.com',
      'parsec.app',
      'parsec.io',
      'parsec.net',
      'parsec.com.mx',
    ]);
    expect(IconFinder.domainsFor(title: 'Parsec', website: 'parsec.app'), [
      'parsec.app',
    ]);
    expect(IconFinder.domainsFor(title: '', website: ''), isEmpty);

    final search = IconFinder.storeSearch('Spotify')!;
    expect(search.scheme, 'https');
    expect(search.queryParameters['term'], 'Spotify');
    expect(IconFinder.storeSearch('  '), isNull);

    expect(IconFinder.matchScore('Parsec', 'Parsec'), 0);
    expect(IconFinder.matchScore('Spotify', 'Spotify: Música y podcasts'), 1);
    expect(IconFinder.matchScore('Parsec', 'Parsec Puzzle Game'), 1);
    expect(IconFinder.matchScore('Netflix', 'Disney+'), isNull);
  });

  test('Generator follows the chosen options', () {
    final noExtras = PasswordGenerator.generate(
      length: 30,
      uppercase: false,
      digits: false,
      symbols: false,
    );
    expect(noExtras, hasLength(30));
    expect(noExtras, matches(RegExp(r'^[a-z]+$')));

    final full = PasswordGenerator.generate(length: 8);
    expect(full, hasLength(8));
    expect(full, matches(RegExp('[A-Z]')));
    expect(full, matches(RegExp('[0-9]')));
    expect(full, matches(RegExp(r'[^a-zA-Z0-9]')));

    final phrase = PasswordGenerator.passphrase(words: 3);
    expect(
      phrase,
      matches(RegExp(r'^[A-Z][a-z]+-[A-Z][a-z]+-[A-Z][a-z]+-\d{2}$')),
    );

    final plain = PasswordGenerator.passphrase(
      words: 5,
      separator: ' ',
      capitalize: false,
      addNumber: false,
    );
    expect(plain.split(' '), hasLength(5));
    expect(plain, matches(RegExp(r'^[a-z ]+$')));

    const options = GeneratorOptions(
      mode: GeneratorMode.passphrase,
      words: 6,
      separator: '.',
    );
    final restored = GeneratorOptions.fromJson(options.toJson());
    expect(restored.mode, GeneratorMode.passphrase);
    expect(restored.words, 6);
    expect(restored.separator, '.');
    expect(GeneratorOptions.fromJson('basura').length, 16);
  });

  test('Password strength rates weak and strong passwords', () {
    expect(PasswordStrengthMeter.evaluate('1234'), PasswordStrength.weak);
    expect(PasswordStrengthMeter.evaluate('12345678'), PasswordStrength.weak);
    expect(PasswordStrengthMeter.evaluate('password1'), PasswordStrength.weak);
    expect(PasswordStrengthMeter.evaluate('aaaaaaaaaa'), PasswordStrength.weak);
    expect(PasswordStrengthMeter.evaluate('Gatito2024'), PasswordStrength.fair);
    expect(
      PasswordStrengthMeter.evaluate(PasswordGenerator.generate()),
      PasswordStrength.strong,
    );
  });

  test('Health report finds weak, repeated and old passwords', () {
    final now = DateTime(2026, 12, 12);
    PasswordEntry entry(String title, String password, DateTime created) =>
        PasswordEntry(
          id: title,
          title: title,
          username: '',
          password: password,
          website: '',
          notes: '',
          createdAt: created,
          updatedAt: created,
        );
    final recent = DateTime(2026, 11, 1);
    final entries = [
      entry('Banco', '123456', recent),
      entry('Gmail', 'Qx7!mP2#vL9z@k', recent),
      entry('Netflix', 'Qx7!mP2#vL9z@k', recent),
      entry('Viejo', 'Tr0mp3ta!Azul#9', DateTime(2025, 1, 1)),
      entry('Renovado', 'Mand4r1na\$Roja7', DateTime(2024, 1, 1)),
      entry('Seguro', 'Pl4n3ta%Verde!2', recent),
    ];

    final report = PasswordHealthReport.analyze(entries, {
      'Renovado': DateTime(2026, 6, 1),
    }, now);

    expect(report.weak.map((e) => e.title), ['Banco']);
    expect(report.reused.single.map((e) => e.title), ['Gmail', 'Netflix']);
    expect(report.old.map((a) => a.entry.title), ['Viejo']);
    expect(report.atRisk, 4);
    expect(report.healthy, 2);
    expect(report.allGood, isFalse);
  });

  testWidgets('Theme follows the system by default', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(_app(preferences));
    await _finishSplash(tester);

    expect(preferences.themeMode, ThemeMode.system);
    expect(_brightness(tester), Brightness.dark);
  });

  test('Card expenses add up by month with interest-free months', () async {
    PocketDatabase memory() => PocketDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final source = memory();
    final target = memory();
    final temp = Directory.systemTemp.createTempSync('pocket_expenses');
    addTearDown(() async {
      await source.close();
      await target.close();
      temp.deleteSync(recursive: true);
    });

    expect(parseMoney('1,234.5'), 123450);
    expect(parseMoney('80'), 8000);
    expect(parseMoney('12.345'), isNull);
    expect(parseMoney('abc'), isNull);
    expect(formatMoney(123450), '\$1,234.50');
    expect(formatMoney(100000000, showCents: false), '\$1,000,000');
    expect(ExpenseCategory.suggest('Súper Walmart'), ExpenseCategory.groceries);
    expect(ExpenseCategory.suggest('Uber Eats cena'), ExpenseCategory.food);
    expect(
      ExpenseCategory.suggest('Uber al aeropuerto'),
      ExpenseCategory.transport,
    );
    expect(
      ExpenseCategory.suggest('Recibo de gas natural'),
      ExpenseCategory.services,
    );
    expect(ExpenseCategory.suggest('xyz'), isNull);

    final repo = ExpenseRepository(source);
    final oro = await repo.saveCard(
      name: 'Oro',
      bank: 'BBVA',
      lastDigits: '1234',
      kind: CardKind.credit,
      color: CardColor.gold,
      cutoffDay: 31,
      paymentDay: 20,
      monthlyBudget: 500000,
    );
    final nu = await repo.saveCard(
      name: 'Nu',
      bank: '',
      lastDigits: '',
      kind: CardKind.debit,
      color: CardColor.purple,
    );
    await repo.saveExpense(
      cardId: oro.id,
      amount: 100000,
      description: 'Pantalla',
      category: ExpenseCategory.shopping,
      spentAt: DateTime(2026, 11, 20),
      installments: 3,
    );
    await repo.saveExpense(
      cardId: oro.id,
      amount: 45050,
      description: 'Súper',
      category: ExpenseCategory.groceries,
      spentAt: DateTime(2026, 12, 2),
    );
    final coffee = await repo.saveExpense(
      cardId: nu.id,
      amount: 6500,
      description: 'Café',
      category: ExpenseCategory.food,
      spentAt: DateTime(2026, 12, 3),
    );

    final book = await repo.watchBook().first;
    final nov = DateTime(2026, 11);
    final dec = DateTime(2026, 12);
    expect(book.total(nov), 33334);
    expect(book.total(dec), 33333 + 45050 + 6500);
    expect(book.total(DateTime(2027, 1)), 33333);
    expect(book.total(DateTime(2027, 2)), 0);
    expect(book.total(dec, cardId: oro.id), 33333 + 45050);
    expect(book.pendingInstallments(dec), 33333);
    expect(book.charges(dec, cardId: oro.id).last.number, 2);
    expect(book.byCategory(dec).keys.first, ExpenseCategory.groceries);

    expect(CardDates.next(31, DateTime(2027, 2, 10)), DateTime(2027, 2, 28));
    expect(CardDates.daysUntil(20, DateTime(2026, 12, 13)), 7);
    expect(CardDates.next(5, DateTime(2026, 12, 13)), DateTime(2027, 1, 5));

    await repo.deleteExpense(coffee.id);
    expect((await repo.load()).total(dec, cardId: nu.id), 0);
    await repo.restoreExpense(coffee);
    expect((await repo.load()).total(dec, cardId: nu.id), 6500);

    final file = await TransferService(source)
        .export(temp, 'clave-segura', backup: true);
    final result = await TransferService(target).import(file, 'clave-segura');
    expect(result.cardsAdded, 2);
    expect(result.expensesAdded, 3);
    final copied = await ExpenseRepository(target).load();
    expect(copied.total(dec), book.total(dec));
    expect(copied.card(oro.id)?.lastDigits, '1234');
    final again = await TransferService(target).import(file, 'clave-segura');
    expect(again.isEmpty, isTrue);

    await repo.deleteCard(oro.id);
    final left = await repo.load();
    expect(left.cards.map((c) => c.name), ['Nu']);
    expect(left.expenses.map((e) => e.description), ['Café']);
  });

  test('Trips count down, group plans by day and pack the bag', () async {
    PocketDatabase memory() => PocketDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final source = memory();
    final target = memory();
    final temp = Directory.systemTemp.createTempSync('pocket_trips');
    addTearDown(() async {
      await source.close();
      await target.close();
      temp.deleteSync(recursive: true);
    });

    final repo = TripRepository(source);
    final today = DateTime.now();
    final cancun = await repo.saveTrip(
      name: 'Cancún',
      kind: TripKind.beach,
      startDate: today.add(const Duration(days: 10)),
      endDate: today.add(const Duration(days: 14)),
    );
    final oaxaca = await repo.saveTrip(
      name: 'Oaxaca',
      kind: TripKind.city,
      startDate: today.subtract(const Duration(days: 40)),
      endDate: today.subtract(const Duration(days: 37)),
    );

    final status = TripStatus.of(cancun);
    expect(status.phase, TripPhase.upcoming);
    expect(status.headline, 'Faltan 10 días');
    expect(status.lengthText, '5 días · 4 noches');
    expect(TripStatus.of(oaxaca).isPast, isTrue);
    final start = DateTime(2027, 1, 5);
    Trip on(DateTime s, DateTime e) =>
        cancun.copyWith(startDate: s, endDate: e);
    expect(
      TripStatus.of(
        on(start, DateTime(2027, 1, 9)),
        DateTime(2027, 1, 4, 20),
      ).headline,
      '¡Mañana te vas!',
    );
    expect(
      TripStatus.of(
        on(start, DateTime(2027, 1, 9)),
        DateTime(2027, 1, 5, 8),
      ).headline,
      '¡Hoy empieza!',
    );
    expect(
      TripStatus.of(
        on(start, DateTime(2027, 1, 9)),
        DateTime(2027, 1, 7),
      ).headline,
      'Día 3 de 5',
    );
    expect(TripStatus.of(on(start, start), start).lengthText, '1 día');

    final day1 = cancun.startDate;
    await repo.savePlan(
      tripId: cancun.id,
      kind: PlanKind.lodging,
      title: 'Hotel',
      startsAt: day1,
      allDay: true,
      confirmation: 'HTL99',
    );
    await repo.savePlan(
      tripId: cancun.id,
      kind: PlanKind.flight,
      title: 'Vuelo AM 524',
      startsAt: day1.add(const Duration(hours: 7, minutes: 30)),
    );
    final tour = await repo.savePlan(
      tripId: cancun.id,
      kind: PlanKind.activity,
      title: 'Xcaret',
      startsAt: day1.add(const Duration(days: 2, hours: 9)),
    );

    var details = (await repo.loadTrip(cancun.id))!;
    expect(details.plansByDay.keys.map(details.dayNumber), [1, 3]);
    expect(details.plansByDay.values.first.map((p) => p.title), [
      'Hotel',
      'Vuelo AM 524',
    ]);

    await repo.deletePlan(tour.id);
    expect((await repo.loadTrip(cancun.id))!.plans, hasLength(2));
    await repo.restorePlan(tour);
    expect((await repo.loadTrip(cancun.id))!.plans, hasLength(3));

    final suggested = await repo.addSuggestions(cancun.id, TripKind.beach);
    expect(suggested, TripKind.beach.packing.length);
    expect(await repo.addSuggestions(cancun.id, TripKind.beach), 0);
    final towel = await repo.addPackingItem(cancun.id, 'Snorkel');
    await repo.setPacked(towel.id, true);
    details = (await repo.loadTrip(cancun.id))!;
    expect(details.packed, 1);
    expect(details.packing.last.label, 'Snorkel');
    await repo.unpackAll(cancun.id);
    expect((await repo.loadTrip(cancun.id))!.packed, 0);

    final summaries = await repo.loadTrips();
    expect(summaries.map((s) => s.trip.name), ['Oaxaca', 'Cancún']);
    expect(summaries.last.plans, 3);
    expect(summaries.last.packing, suggested + 1);
    expect(await source.watchSavedCount().first, 2);

    final file = await TransferService(source)
        .export(temp, 'clave-segura', backup: true);
    final result = await TransferService(target).import(file, 'clave-segura');
    expect(result.tripsAdded, 2);
    final copied = (await TripRepository(target).loadTrip(cancun.id))!;
    expect(copied.plans.first.confirmation, 'HTL99');
    expect(copied.packing, hasLength(suggested + 1));
    final again = await TransferService(target).import(file, 'clave-segura');
    expect(again.isEmpty, isTrue);

    await repo.deleteTrip(cancun.id);
    expect(await repo.loadTrip(cancun.id), isNull);
    expect(await source.select(source.tripPlans).get(), isEmpty);
    expect(await source.select(source.packingItems).get(), isEmpty);
  });

  test('Reminders repeat, warn ahead and count birthdays', () async {
    PocketDatabase memory() => PocketDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final source = memory();
    final target = memory();
    final temp = Directory.systemTemp.createTempSync('pocket_reminders');
    addTearDown(() async {
      await source.close();
      await target.close();
      temp.deleteSync(recursive: true);
    });

    final repo = ReminderRepository(source);
    final ana = await repo.save(
      title: 'Cumpleaños de Ana',
      kind: ReminderKind.birthday,
      startsAt: DateTime(1995, 12, 20, 9),
      repeat: ReminderRepeat.yearly,
      advanceDays: [1, 0, 1],
    );
    expect(ana.advanceDays, '0,1');
    final now = DateTime(2026, 12, 14, 10);
    expect(ReminderSchedule.next(ana, now), DateTime(2026, 12, 20, 9));
    expect(ReminderSchedule.daysUntil(ana, now), 6);
    expect(ReminderSchedule.yearsAt(ana, DateTime(2026, 12, 20, 9)), 31);
    expect(
      ReminderSchedule.next(ana, DateTime(2026, 12, 20, 22)),
      DateTime(2026, 12, 20, 9),
    );
    expect(
      ReminderSchedule.next(ana, DateTime(2026, 12, 21)),
      DateTime(2027, 12, 20, 9),
    );

    final alerts = ReminderSchedule.alerts([ana], now: now);
    expect(alerts.map((a) => a.fireAt).take(2), [
      DateTime(2026, 12, 19, 9),
      DateTime(2026, 12, 20, 9),
    ]);
    final eve = reminderMessage(alerts.first);
    expect(eve.title, '🎂 Mañana es el cumpleaños de Ana');
    expect(
      eve.body,
      'Domingo 20 de diciembre · cumple 31 años. '
      'Aún tienes tiempo de preparar un detalle.',
    );
    final day = reminderMessage(alerts[1]);
    expect(day.title, '🎂 Hoy es el cumpleaños de Ana');
    expect(
      day.body,
      'Cumple 31 años. ¡Mándale un mensaje o llámale para felicitarle! 🎉',
    );
    final mom = ana.copyWith(title: 'Mamá', knowsYear: false);
    expect(
      reminderMessage(ReminderSchedule.alerts([mom], now: now)[1]).title,
      '🎂 Hoy es el cumpleaños de Mamá',
    );
    expect(
      reminderMessage(ReminderSchedule.alerts([mom], now: now)[1]).body,
      '¡Mándale un mensaje o llámale para felicitarle! 🎉',
    );
    expect(alerts, hasLength(4));

    final rent = await repo.save(
      title: 'Pagar la renta',
      kind: ReminderKind.payment,
      startsAt: DateTime(2026, 1, 31, 8),
      repeat: ReminderRepeat.monthly,
      advanceDays: [0],
    );
    expect(
      ReminderSchedule.next(rent, DateTime(2027, 2, 3)),
      DateTime(2027, 2, 28, 8),
    );
    final leap = ana.copyWith(startsAt: DateTime(2024, 2, 29, 9));
    expect(
      ReminderSchedule.next(leap, DateTime(2027, 1, 1)),
      DateTime(2027, 2, 28, 9),
    );
    final pills = ana.copyWith(
      repeat: ReminderRepeat.daily,
      startsAt: DateTime(2026, 12, 1, 21),
      advanceDays: '0',
    );
    expect(ReminderSchedule.alerts([pills], now: now), hasLength(10));
    expect(
      ReminderSchedule.alerts([pills], now: now).first.fireAt,
      DateTime(2026, 12, 14, 21),
    );

    final dentist = await repo.save(
      title: 'Dentista',
      kind: ReminderKind.health,
      startsAt: DateTime(2026, 12, 10, 16),
      repeat: ReminderRepeat.none,
      advanceDays: [0],
    );
    expect(ReminderSchedule.next(dentist, now), isNull);
    expect(ReminderSchedule.alerts([dentist], now: now), isEmpty);

    await repo.setEnabled(ana.id, false);
    var all = await repo.loadAll();
    expect(ReminderSchedule.alerts(all, now: now).map((a) => a.reminder.id), {
      rent.id,
    });
    await repo.setEnabled(ana.id, true);
    await repo.setDone(dentist.id, true);
    all = await repo.loadAll();
    expect(all.firstWhere((r) => r.id == dentist.id).doneAt, isNotNull);
    expect(await source.watchSavedCount().first, 3);

    final file = await TransferService(source)
        .export(temp, 'clave-segura', backup: true);
    final result = await TransferService(target).import(file, 'clave-segura');
    expect(result.remindersAdded, 3);
    final copied = await ReminderRepository(target).loadAll();
    expect(
      copied.firstWhere((r) => r.id == ana.id).startsAt,
      DateTime(1995, 12, 20, 9),
    );
    final again = await TransferService(target).import(file, 'clave-segura');
    expect(again.isEmpty, isTrue);

    await repo.delete(rent.id);
    expect(
      (await repo.loadAll()).map((r) => r.title),
      isNot(contains('Pagar la renta')),
    );
    await repo.restore(rent);
    expect(await repo.loadAll(), hasLength(3));
  });

  test('Global search finds the same word across Pocket', () async {
    final db = PocketDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);

    final personal = PasswordRepository(db);
    final work = PasswordRepository(db, vault: PasswordVault.work);
    final netflix = PasswordEntry.create(
      title: 'Netflix',
      username: 'familia@correo.com',
      password: 'Secreta1!',
      website: 'netflix.com',
      notes: '',
    );
    await personal.save(netflix);
    final old = PasswordEntry.create(
      title: 'Netflix viejo',
      username: '',
      password: 'Vieja1!',
      website: '',
      notes: '',
    );
    await personal.save(old);
    await personal.moveToTrash(old.id);
    await work.save(
      PasswordEntry.create(
        title: 'VPN de la oficina',
        username: 'ruben',
        password: 'Trabajo1!',
        website: '',
        notes: '',
      ),
    );

    final expenses = ExpenseRepository(db);
    final oro = await expenses.saveCard(
      name: 'Oro',
      bank: 'BBVA',
      lastDigits: '1234',
      kind: CardKind.credit,
      color: CardColor.gold,
    );
    await expenses.saveSubscription(
      cardId: oro.id,
      name: 'Netflix',
      amount: 29900,
      category: ExpenseCategory.subscriptions,
      day: 10,
      chargedThisMonth: true,
      now: DateTime(2026, 12, 14),
    );
    await ReminderRepository(db).save(
      title: 'Cancelar la prueba de Netflix',
      kind: ReminderKind.task,
      startsAt: DateTime(2026, 12, 20, 9),
      repeat: ReminderRepeat.none,
      advanceDays: [0],
    );
    await ReminderRepository(db).save(
      title: 'Cumpleaños de Ana',
      kind: ReminderKind.birthday,
      startsAt: DateTime(1995, 12, 20, 9),
      repeat: ReminderRepeat.yearly,
      advanceDays: [0],
    );
    final trips = TripRepository(db);
    final cancun = await trips.saveTrip(
      name: 'Cancún',
      kind: TripKind.beach,
      startDate: DateTime(2027, 3, 1),
      endDate: DateTime(2027, 3, 5),
    );
    await trips.savePlan(
      tripId: cancun.id,
      kind: PlanKind.lodging,
      title: 'Hotel Xcaret',
      startsAt: DateTime(2027, 3, 1, 15),
    );
    await DocumentRepository(db).save(
      kind: DocumentKind.passport,
      title: 'Pasaporte',
      holder: 'Rubén Elizalde',
      number: 'G12345678',
      photos: const [],
    );

    final data = await SearchData.load(db);
    final hits = data.search('netflix');
    expect(hits.passwords.map((p) => p.title), ['Netflix']);
    expect(hits.subscriptions.single.name, 'Netflix');
    expect(hits.expenses.single.description, 'Netflix');
    expect(hits.reminders.single.title, 'Cancelar la prueba de Netflix');
    expect(hits.count(SearchSection.expenses), 2);
    expect(hits.total, 4);

    expect(
      data.search('  CUMPLEANOS ana ').reminders.single.title,
      'Cumpleaños de Ana',
    );
    expect(data.search('cancun').trips.single.name, 'Cancún');
    expect(data.search('xcaret').plans.single.tripId, cancun.id);
    expect(data.search('ruben').documents.single.title, 'Pasaporte');
    expect(data.search('g1234').documents, hasLength(1));
    expect(data.search('oficina').passwords.single.vault, PasswordVault.work);
    expect(data.search('bbva 1234').cards.single.id, oro.id);
    expect(data.search('netflix ana').isEmpty, isTrue);
    expect(data.search('   ').isEmpty, isTrue);
    expect(normalizeSearch('Ñandú  ÁRBOL'), 'nandu arbol');
  });

  test('Subscriptions charge monthly and cards remind payments', () async {
    PocketDatabase memory() => PocketDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final source = memory();
    final target = memory();
    final temp = Directory.systemTemp.createTempSync('pocket_subscriptions');
    addTearDown(() async {
      await source.close();
      await target.close();
      temp.deleteSync(recursive: true);
    });

    final repo = ExpenseRepository(source);
    final reminders = ReminderRepository(source);
    final oro = await repo.saveCard(
      name: 'Oro',
      bank: 'BBVA',
      lastDigits: '1234',
      kind: CardKind.credit,
      color: CardColor.gold,
      paymentDay: 31,
      monthlyBudget: 300000,
    );
    var payment = (await reminders.loadAll()).single;
    expect(payment.cardId, oro.id);
    expect(payment.title, 'Tarjeta Oro');
    expect(payment.repeat, ReminderRepeat.monthly);
    final now = DateTime(2026, 12, 14, 10);
    final alerts = ReminderSchedule.alerts([payment], now: now);
    expect(alerts.take(2).map((a) => a.fireAt), [
      DateTime(2026, 12, 28, 9),
      DateTime(2026, 12, 31, 9),
    ]);
    expect(
      alerts.firstWhere((a) => a.fireAt == DateTime(2027, 2, 28, 9)).daysBefore,
      0,
    );
    expect(
      reminderMessage(alerts[1]).title,
      '💳 Hoy es el día de pago: Tarjeta Oro',
    );
    expect(
      reminderMessage(alerts.first).title,
      '💳 En 3 días es el día de pago: Tarjeta Oro',
    );

    await repo.saveCard(
      existing: oro,
      name: 'Oro',
      bank: 'BBVA',
      lastDigits: '1234',
      kind: CardKind.credit,
      color: CardColor.gold,
      paymentDay: 31,
      paymentAlert: false,
    );
    expect(await reminders.loadAll(), isEmpty);
    await repo.saveCard(
      existing: oro,
      name: 'Oro',
      bank: 'BBVA',
      lastDigits: '1234',
      kind: CardKind.credit,
      color: CardColor.gold,
      paymentDay: 31,
      monthlyBudget: 300000,
    );
    await (source.delete(source.reminders)).go();
    await repo.refresh(now);
    payment = (await reminders.loadAll()).single;
    expect(payment.cardId, oro.id);

    final netflix = await repo.saveSubscription(
      cardId: oro.id,
      name: 'Netflix',
      amount: 29900,
      category: ExpenseCategory.subscriptions,
      day: 15,
      now: now,
    );
    expect(netflix.firstChargeAt, DateTime(2026, 12, 15));
    expect(SubscriptionSchedule.next(netflix, now), DateTime(2026, 12, 15));
    var book = await repo.load();
    expect(book.expenses, isEmpty);

    final gym = await repo.saveSubscription(
      cardId: oro.id,
      name: 'Gimnasio',
      amount: 70000,
      category: ExpenseCategory.health,
      day: 10,
      chargedThisMonth: true,
      now: now,
    );
    book = await repo.load();
    expect(
      book.expenses.single.id,
      SubscriptionSchedule.expenseId(gym, DateTime(2026, 12)),
    );
    expect(book.expenses.single.spentAt, DateTime(2026, 12, 10));
    expect(book.expenses.single.subscriptionId, gym.id);

    final spotify = await repo.saveSubscription(
      cardId: oro.id,
      name: 'Spotify',
      amount: 12900,
      category: ExpenseCategory.subscriptions,
      day: 31,
      chargedThisMonth: false,
      now: now,
    );
    expect(spotify.firstChargeAt, DateTime(2026, 12, 31));

    expect(await repo.chargeDueSubscriptions(DateTime(2027, 3, 1)), 8);
    expect(await repo.chargeDueSubscriptions(DateTime(2027, 3, 1)), 0);
    book = await repo.load();
    expect(
      book.expenses
          .where((e) => e.subscriptionId == spotify.id)
          .map((e) => e.spentAt),
      unorderedEquals([
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 31),
        DateTime(2027, 2, 28),
      ]),
    );
    expect(book.total(DateTime(2027, 1)), 29900 + 70000 + 12900);
    expect(book.history(DateTime(2027, 2)).map((m) => m.amount), [
      0,
      0,
      0,
      29900 + 70000 + 12900,
      99900 + 12900,
      99900 + 12900,
    ]);
    expect(SubscriptionSchedule.monthlyTotal(book.subscriptions), 112800);

    final gymNow = book.subscriptions.firstWhere((s) => s.id == gym.id);
    await repo.setSubscriptionActive(gymNow, false, DateTime(2027, 3, 2));
    expect(await repo.chargeDueSubscriptions(DateTime(2027, 5, 20)), 5);
    book = await repo.load();
    final paused = book.subscriptions.firstWhere((s) => s.id == gym.id);
    expect(SubscriptionSchedule.next(paused, DateTime(2027, 5, 20)), isNull);
    await repo.setSubscriptionActive(paused, true, DateTime(2027, 5, 5));
    expect(await repo.chargeDueSubscriptions(DateTime(2027, 5, 20)), 1);
    book = await repo.load();
    expect(
      book.expenses
          .where((e) => e.subscriptionId == gym.id)
          .map((e) => e.spentAt.month),
      unorderedEquals([12, 1, 2, 5]),
    );

    final file = await TransferService(source)
        .export(temp, 'clave-segura', backup: true);
    await TransferService(target).import(file, 'clave-segura');
    final copied = ExpenseRepository(target);
    expect((await copied.load()).subscriptions, hasLength(3));
    expect(await copied.chargeDueSubscriptions(DateTime(2027, 5, 20)), 0);
    expect((await ReminderRepository(target).loadAll()).single.cardId, oro.id);

    await repo.deleteCard(oro.id);
    expect((await repo.load()).subscriptions, isEmpty);
    expect(await reminders.loadAll(), isEmpty);
  });

  test('Documents keep photos and warn before they expire', () async {
    PocketDatabase memory() => PocketDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final source = memory();
    final target = memory();
    final temp = Directory.systemTemp.createTempSync('pocket_documents');
    addTearDown(() async {
      await source.close();
      await target.close();
      temp.deleteSync(recursive: true);
    });

    final repo = DocumentRepository(source);
    final front = Uint8List.fromList([1, 2, 3]);
    final back = Uint8List.fromList([4, 5, 6]);
    final passport = await repo.save(
      kind: DocumentKind.passport,
      title: 'Pasaporte',
      holder: 'Rubén',
      number: 'G12345678',
      expiresAt: DateTime(2027, 2, 12, 15),
      alertDays: [60, 0, 30, 30],
      photos: [front, back],
    );
    expect(passport.expiresAt, DateTime(2027, 2, 12));
    expect(passport.alertDays, '0,30,60');

    final now = DateTime(2026, 12, 14, 10);
    final expiry = DocumentExpiry.of(passport, now);
    expect(expiry.state, ExpiryState.soon);
    expect(expiry.label, 'Vence en 60 días');
    expect(
      DocumentExpiry.of(passport, DateTime(2027, 2, 14)).label,
      'Venció hace 2 días',
    );
    expect(DocumentExpiry.of(passport, DateTime(2026, 1, 1)).label, 'Vigente');

    var details = (await repo.load(passport.id))!;
    expect(details.photos.map((p) => p.image), [front, back]);
    final reminder = details.reminder!;
    expect(reminder.kind, ReminderKind.document);
    expect(reminder.startsAt, DateTime(2027, 2, 12, 9));
    expect(reminder.documentId, passport.id);
    final alerts = ReminderSchedule.alerts([reminder], now: now);
    expect(alerts.map((a) => a.fireAt), [
      DateTime(2027, 1, 13, 9),
      DateTime(2027, 2, 12, 9),
    ]);
    final early = reminderMessage(alerts.first);
    expect(early.title, '🪪 Vence en 30 días: Pasaporte');
    expect(early.body, contains('Vence el viernes 12 de febrero'));
    expect(early.body, isNot(contains('G12345678')));
    expect(reminderMessage(alerts.last).title, '🪪 Hoy vence: Pasaporte');

    final curp = await repo.save(
      kind: DocumentKind.curp,
      title: 'CURP',
      number: 'ABCD000000HDFXXX00',
      photos: const [],
    );
    expect((await repo.load(curp.id))!.reminder, isNull);
    expect(DocumentExpiry.of(curp, now).state, ExpiryState.none);
    expect(await source.watchSavedCount().first, 3);

    final file = await TransferService(source)
        .export(temp, 'clave-segura', backup: true);
    final result = await TransferService(target).import(file, 'clave-segura');
    expect(result.documentsAdded, 2);
    expect(result.remindersAdded, 1);
    final copied = (await DocumentRepository(target).load(passport.id))!;
    expect(copied.photos.map((p) => p.image), [front, back]);
    expect(copied.reminder?.documentId, passport.id);
    final again = await TransferService(target).import(file, 'clave-segura');
    expect(again.isEmpty, isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 1100));
    await repo.save(
      existing: passport,
      kind: passport.kind,
      title: passport.title,
      photos: [back],
    );
    details = (await repo.load(passport.id))!;
    expect(details.photos, hasLength(1));
    expect(details.reminder, isNull);
    final updated = await TransferService(target).import(
      await TransferService(source).export(temp, 'clave-segura'),
      'clave-segura',
    );
    expect(updated.documentsUpdated, 1);
    expect(
      (await DocumentRepository(target).load(passport.id))!.photos.single.image,
      back,
    );
    expect(
      (await DocumentRepository(target).load(passport.id))!.reminder,
      isNull,
    );

    await repo.delete(passport.id);
    expect(await repo.load(passport.id), isNull);
    expect(await ReminderRepository(source).loadAll(), isEmpty);
    expect(await source.select(source.documentPhotos).get(), isEmpty);
  });

  testWidgets('Theme menu switches mode and remembers it', (tester) async {
    final preferences = await _preferences({'privacy_intro_seen': true});
    await tester.pumpWidget(_app(preferences));
    await _finishSplash(tester);

    expect(_brightness(tester), Brightness.light);

    await tester.tap(find.byTooltip('Tema'));
    await tester.pumpAndSettle();
    await tester.tap(_themeOption('Oscuro'));
    await tester.pumpAndSettle();

    expect(_brightness(tester), Brightness.dark);
    expect(preferences.themeMode, ThemeMode.dark);

    await tester.tap(find.byTooltip('Tema'));
    await tester.pumpAndSettle();
    await tester.tap(_themeOption('Claro'));
    await tester.pumpAndSettle();

    expect(_brightness(tester), Brightness.light);
    expect(preferences.themeMode, ThemeMode.light);
  });
}

Brightness _brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(HomeScreen))).brightness;

Finder _themeOption(String label) =>
    find.widgetWithText(CheckedPopupMenuItem<ThemeMode>, label);
