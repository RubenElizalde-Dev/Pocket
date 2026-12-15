import 'package:drift/drift.dart';

import '../../core/database/pocket_database.dart';
import '../../core/utils/random_hex.dart';
import '../reminders/reminder_repository.dart';
import '../reminders/reminder_style.dart';
import 'document_style.dart';

enum ExpiryState { none, valid, soon, expired }

class DocumentExpiry {
  const DocumentExpiry(this.state, this.days);

  factory DocumentExpiry.of(PocketDocument document, [DateTime? now]) {
    final expires = document.expiresAt;
    if (expires == null) return const DocumentExpiry(ExpiryState.none, 0);
    final today = now ?? DateTime.now();
    final days = DateTime(
      expires.year,
      expires.month,
      expires.day,
    ).difference(DateTime(today.year, today.month, today.day)).inDays;
    if (days < 0) return DocumentExpiry(ExpiryState.expired, days);
    if (days <= soonDays) return DocumentExpiry(ExpiryState.soon, days);
    return DocumentExpiry(ExpiryState.valid, days);
  }

  static const soonDays = 90;

  final ExpiryState state;
  final int days;

  String get label => switch (state) {
    ExpiryState.none => 'Sin vencimiento',
    ExpiryState.expired when days == -1 => 'Venció ayer',
    ExpiryState.expired => 'Venció hace ${-days} días',
    ExpiryState.soon when days == 0 => 'Vence hoy',
    ExpiryState.soon when days == 1 => 'Vence mañana',
    ExpiryState.soon => 'Vence en $days días',
    ExpiryState.valid => 'Vigente',
  };
}

class DocumentSummary {
  const DocumentSummary({
    required this.document,
    required this.cover,
    required this.photos,
  });

  final PocketDocument document;
  final Uint8List? cover;
  final int photos;
}

class DocumentDetails {
  const DocumentDetails({
    required this.document,
    required this.photos,
    required this.reminder,
  });

  final PocketDocument document;
  final List<DocumentPhoto> photos;
  final Reminder? reminder;
}

abstract final class DocumentAlerts {
  static List<int> parse(String value) =>
      value
          .split(',')
          .map((v) => int.tryParse(v.trim()))
          .whereType<int>()
          .where((v) => v >= 0)
          .toSet()
          .toList()
        ..sort();

  static String encode(Iterable<int> days) {
    final values = days.where((v) => v >= 0).toSet().toList()..sort();
    return values.join(',');
  }
}

class DocumentRepository {
  const DocumentRepository(this._db);

  final PocketDatabase _db;

  static String reminderIdFor(String documentId) => 'doc-$documentId';

  Stream<List<DocumentSummary>> watchAll() => _db
      .customSelect('SELECT 1', readsFrom: {_db.documents, _db.documentPhotos})
      .watch()
      .asyncMap((_) => loadAll());

  Future<List<DocumentSummary>> loadAll() async {
    final documents = await (_db.select(
      _db.documents,
    )..orderBy([(d) => OrderingTerm.asc(d.title)])).get();
    final counts = <String, int>{};
    final covers = <String, Uint8List>{};
    final rows = await _db
        .customSelect(
          'SELECT document_id, count(*) AS c FROM document_photos '
          'GROUP BY document_id',
          readsFrom: {_db.documentPhotos},
        )
        .get();
    for (final row in rows) {
      counts[row.read<String>('document_id')] = row.read<int>('c');
    }
    final firsts = await (_db.select(
      _db.documentPhotos,
    )..where((p) => p.position.equals(0))).get();
    for (final photo in firsts) {
      covers[photo.documentId] = photo.image;
    }
    return [
      for (final document in documents)
        DocumentSummary(
          document: document,
          cover: covers[document.id],
          photos: counts[document.id] ?? 0,
        ),
    ];
  }

  Stream<DocumentDetails?> watch(String id) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.documents, _db.documentPhotos, _db.reminders},
      )
      .watch()
      .asyncMap((_) => load(id));

  Future<DocumentDetails?> load(String id) async {
    final document = await (_db.select(
      _db.documents,
    )..where((d) => d.id.equals(id))).getSingleOrNull();
    if (document == null) return null;
    final photos =
        await (_db.select(_db.documentPhotos)
              ..where((p) => p.documentId.equals(id))
              ..orderBy([(p) => OrderingTerm.asc(p.position)]))
            .get();
    final reminder = await (_db.select(
      _db.reminders,
    )..where((r) => r.documentId.equals(id))).getSingleOrNull();
    return DocumentDetails(
      document: document,
      photos: photos,
      reminder: reminder,
    );
  }

  Future<PocketDocument> save({
    PocketDocument? existing,
    required DocumentKind kind,
    required String title,
    String holder = '',
    String number = '',
    DateTime? issuedAt,
    DateTime? expiresAt,
    List<int> alertDays = const [],
    String notes = '',
    required List<Uint8List> photos,
  }) async {
    final now = DateTime.now();
    final document = PocketDocument(
      id: existing?.id ?? randomHex(16),
      kind: kind,
      title: title,
      holder: holder,
      number: number,
      issuedAt: issuedAt,
      expiresAt: expiresAt == null
          ? null
          : DateTime(expiresAt.year, expiresAt.month, expiresAt.day),
      alertDays: DocumentAlerts.encode(alertDays),
      notes: notes,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await _db.transaction(() async {
      await _db.into(_db.documents).insertOnConflictUpdate(document);
      await (_db.delete(
        _db.documentPhotos,
      )..where((p) => p.documentId.equals(document.id))).go();
      for (var i = 0; i < photos.length && i < maxDocumentPhotos; i++) {
        await _db
            .into(_db.documentPhotos)
            .insert(
              DocumentPhoto(
                id: randomHex(16),
                documentId: document.id,
                image: photos[i],
                position: i,
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
      await _syncReminder(document);
    });
    return document;
  }

  Future<void> _syncReminder(PocketDocument document) async {
    final expires = document.expiresAt;
    final days = DocumentAlerts.parse(document.alertDays);
    final reminderId = reminderIdFor(document.id);
    if (expires == null || days.isEmpty) {
      await (_db.delete(
        _db.reminders,
      )..where((r) => r.documentId.equals(document.id))).go();
      return;
    }
    final existing = await (_db.select(
      _db.reminders,
    )..where((r) => r.documentId.equals(document.id))).getSingleOrNull();
    final now = DateTime.now();
    await _db
        .into(_db.reminders)
        .insertOnConflictUpdate(
          Reminder(
            id: existing?.id ?? reminderId,
            title: document.title,
            kind: ReminderKind.document,
            startsAt: DateTime(expires.year, expires.month, expires.day, 9),
            repeat: ReminderRepeat.none,
            advanceDays: ReminderSchedule.encodeAdvance(days),
            knowsYear: false,
            enabled: existing?.enabled ?? true,
            notes: '',
            documentId: document.id,
            createdAt: existing?.createdAt ?? now,
            updatedAt: now,
          ),
        );
  }

  Future<void> delete(String id) => _db.transaction(() async {
    await (_db.delete(
      _db.documentPhotos,
    )..where((p) => p.documentId.equals(id))).go();
    await (_db.delete(
      _db.reminders,
    )..where((r) => r.documentId.equals(id))).go();
    await (_db.delete(_db.documents)..where((d) => d.id.equals(id))).go();
  });
}
