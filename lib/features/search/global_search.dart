import 'package:drift/drift.dart';

import '../../core/database/pocket_database.dart';
import '../passwords/password_entry.dart';
import '../passwords/password_vault.dart';

enum SearchSection {
  passwords('Contraseñas'),
  expenses('Gastos'),
  trips('Viajes'),
  reminders('Recordatorios'),
  documents('Documentos');

  const SearchSection(this.label);

  final String label;
}

String normalizeSearch(String text) {
  const from = 'áàäâãéèëêíìïîóòöôõúùüûñç';
  const to = 'aaaaaeeeeiiiiooooouuuunc';
  final buffer = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    final index = from.indexOf(char);
    buffer.write(index < 0 ? char : to[index]);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

bool _matches(List<String> terms, Iterable<String> fields) {
  final haystack = normalizeSearch(fields.join(' '));
  return terms.every(haystack.contains);
}

class SearchData {
  const SearchData({
    this.passwords = const [],
    this.cards = const [],
    this.expenses = const [],
    this.subscriptions = const [],
    this.trips = const [],
    this.plans = const [],
    this.reminders = const [],
    this.documents = const [],
  });

  final List<PasswordEntry> passwords;
  final List<PaymentCard> cards;
  final List<CardExpense> expenses;
  final List<Subscription> subscriptions;
  final List<Trip> trips;
  final List<TripPlan> plans;
  final List<Reminder> reminders;
  final List<PocketDocument> documents;

  static Future<SearchData> load(PocketDatabase db) async {
    return SearchData(
      passwords: await (db.select(
        db.personalPasswords,
      )..where((p) => p.deletedAt.isNull())).get(),
      cards: await db.select(db.paymentCards).get(),
      expenses: await (db.select(
        db.cardExpenses,
      )..orderBy([(e) => OrderingTerm.desc(e.spentAt)])).get(),
      subscriptions: await db.select(db.subscriptions).get(),
      trips: await (db.select(
        db.trips,
      )..orderBy([(t) => OrderingTerm.desc(t.startDate)])).get(),
      plans: await db.select(db.tripPlans).get(),
      reminders: await db.select(db.reminders).get(),
      documents: await db.select(db.documents).get(),
    );
  }

  PaymentCard? card(String id) {
    for (final card in cards) {
      if (card.id == id) return card;
    }
    return null;
  }

  Trip? trip(String id) {
    for (final trip in trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }

  SearchResults search(String query) {
    final terms = normalizeSearch(query).split(' ')
      ..removeWhere((t) => t.isEmpty);
    if (terms.isEmpty) return const SearchResults();

    final passwordHits =
        [
          for (final p in passwords)
            if (_matches(terms, [
              p.title,
              p.username,
              p.website,
              p.vault == PasswordVault.work ? 'trabajo' : '',
            ]))
              p,
        ]..sort((a, b) {
          final fav = (b.favorite ? 1 : 0) - (a.favorite ? 1 : 0);
          return fav != 0
              ? fav
              : a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });

    final cardHits = [
      for (final c in cards)
        if (_matches(terms, [c.name, c.bank, c.lastDigits, 'tarjeta'])) c,
    ];
    final subscriptionHits = [
      for (final s in subscriptions)
        if (_matches(terms, [s.name, 'suscripcion', s.category.label])) s,
    ];
    final expenseHits = [
      for (final e in expenses)
        if (_matches(terms, [e.description, e.notes])) e,
    ];

    final tripHits = <Trip>{
      for (final t in trips)
        if (_matches(terms, [t.name, t.notes, t.kind.label])) t,
    };
    final planHits = [
      for (final p in plans)
        if (_matches(terms, [p.title, p.place, p.notes, p.kind.label]) &&
            trip(p.tripId) != null)
          p,
    ];

    final reminderHits = [
      for (final r in reminders)
        if (_matches(terms, [r.title, r.notes, r.kind.label])) r,
    ];

    final documentHits = [
      for (final d in documents)
        if (_matches(terms, [
          d.title,
          d.holder,
          d.number,
          d.kind.label,
          d.notes,
        ]))
          d,
    ];

    return SearchResults(
      passwords: passwordHits,
      cards: cardHits,
      subscriptions: subscriptionHits,
      expenses: expenseHits,
      trips: tripHits.toList(),
      plans: planHits,
      reminders: reminderHits,
      documents: documentHits,
    );
  }
}

class SearchResults {
  const SearchResults({
    this.passwords = const [],
    this.cards = const [],
    this.subscriptions = const [],
    this.expenses = const [],
    this.trips = const [],
    this.plans = const [],
    this.reminders = const [],
    this.documents = const [],
  });

  final List<PasswordEntry> passwords;
  final List<PaymentCard> cards;
  final List<Subscription> subscriptions;
  final List<CardExpense> expenses;
  final List<Trip> trips;
  final List<TripPlan> plans;
  final List<Reminder> reminders;
  final List<PocketDocument> documents;

  int count(SearchSection section) => switch (section) {
    SearchSection.passwords => passwords.length,
    SearchSection.expenses =>
      cards.length + subscriptions.length + expenses.length,
    SearchSection.trips => trips.length + plans.length,
    SearchSection.reminders => reminders.length,
    SearchSection.documents => documents.length,
  };

  int get total => SearchSection.values.fold(0, (sum, s) => sum + count(s));

  bool get isEmpty => total == 0;
}
