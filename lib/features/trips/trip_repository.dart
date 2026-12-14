import 'package:drift/drift.dart';

import '../../core/database/pocket_database.dart';
import '../../core/utils/random_hex.dart';
import 'trip_style.dart';

DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

enum TripPhase { upcoming, today, ongoing, past }

class TripStatus {
  const TripStatus(this.phase, this.days, this.day, this.length);

  factory TripStatus.of(Trip trip, [DateTime? now]) {
    final today = dayOf(now ?? DateTime.now());
    final start = dayOf(trip.startDate);
    final end = dayOf(trip.endDate);
    final length = end.difference(start).inDays + 1;
    if (today.isBefore(start)) {
      final days = start.difference(today).inDays;
      return TripStatus(TripPhase.upcoming, days, 0, length);
    }
    if (today.isAfter(end)) {
      return TripStatus(
        TripPhase.past,
        today.difference(end).inDays,
        0,
        length,
      );
    }
    final day = today.difference(start).inDays + 1;
    return TripStatus(
      day == 1 ? TripPhase.today : TripPhase.ongoing,
      0,
      day,
      length,
    );
  }

  final TripPhase phase;
  final int days;
  final int day;
  final int length;

  bool get isPast => phase == TripPhase.past;

  String get headline => switch (phase) {
    TripPhase.upcoming when days == 1 => '¡Mañana te vas!',
    TripPhase.upcoming => 'Faltan $days días',
    TripPhase.today => '¡Hoy empieza!',
    TripPhase.ongoing => 'Día $day de $length',
    TripPhase.past when days == 0 => 'Terminó hoy',
    TripPhase.past => 'Terminó',
  };

  String get lengthText {
    if (length == 1) return '1 día';
    final nights = length - 1;
    return '$length días · $nights ${nights == 1 ? 'noche' : 'noches'}';
  }
}

class TripSummary {
  const TripSummary({
    required this.trip,
    required this.plans,
    required this.packed,
    required this.packing,
  });

  final Trip trip;
  final int plans;
  final int packed;
  final int packing;
}

class TripDetails {
  const TripDetails({
    required this.trip,
    required this.plans,
    required this.packing,
  });

  final Trip trip;
  final List<TripPlan> plans;
  final List<PackingItem> packing;

  int get packed => packing.where((item) => item.packed).length;

  Map<DateTime, List<TripPlan>> get plansByDay {
    final result = <DateTime, List<TripPlan>>{};
    for (final plan in plans) {
      result.putIfAbsent(dayOf(plan.startsAt), () => []).add(plan);
    }
    return result;
  }

  int dayNumber(DateTime date) =>
      dayOf(date).difference(dayOf(trip.startDate)).inDays + 1;
}

class TripRepository {
  const TripRepository(this._db);

  final PocketDatabase _db;

  Stream<List<TripSummary>> watchTrips() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.trips, _db.tripPlans, _db.packingItems},
      )
      .watch()
      .asyncMap((_) => loadTrips());

  Future<List<TripSummary>> loadTrips() async {
    final trips = await (_db.select(
      _db.trips,
    )..orderBy([(t) => OrderingTerm.asc(t.startDate)])).get();
    final plans = await _db.select(_db.tripPlans).get();
    final packing = await _db.select(_db.packingItems).get();
    return [
      for (final trip in trips)
        TripSummary(
          trip: trip,
          plans: plans.where((p) => p.tripId == trip.id).length,
          packing: packing.where((p) => p.tripId == trip.id).length,
          packed: packing.where((p) => p.tripId == trip.id && p.packed).length,
        ),
    ];
  }

  Stream<TripDetails?> watchTrip(String id) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.trips, _db.tripPlans, _db.packingItems},
      )
      .watch()
      .asyncMap((_) => loadTrip(id));

  Future<TripDetails?> loadTrip(String id) async {
    final trip = await (_db.select(
      _db.trips,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (trip == null) return null;
    final plans =
        await (_db.select(_db.tripPlans)
              ..where((p) => p.tripId.equals(id))
              ..orderBy([
                (p) => OrderingTerm.asc(p.startsAt),
                (p) => OrderingTerm.desc(p.allDay),
                (p) => OrderingTerm.asc(p.createdAt),
              ]))
            .get();
    final packing =
        await (_db.select(_db.packingItems)
              ..where((p) => p.tripId.equals(id))
              ..orderBy([
                (p) => OrderingTerm.asc(p.packed),
                (p) => OrderingTerm.asc(p.createdAt),
              ]))
            .get();
    return TripDetails(trip: trip, plans: plans, packing: packing);
  }

  Future<Trip> saveTrip({
    Trip? existing,
    required String name,
    required TripKind kind,
    required DateTime startDate,
    required DateTime endDate,
    String notes = '',
  }) async {
    final now = DateTime.now();
    final start = dayOf(startDate);
    final end = dayOf(endDate);
    final trip = Trip(
      id: existing?.id ?? randomHex(16),
      name: name,
      kind: kind,
      startDate: start,
      endDate: end.isBefore(start) ? start : end,
      notes: notes,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await _db.into(_db.trips).insertOnConflictUpdate(trip);
    return trip;
  }

  Future<void> deleteTrip(String id) => _db.transaction(() async {
    await (_db.delete(_db.tripPlans)..where((p) => p.tripId.equals(id))).go();
    await (_db.delete(
      _db.packingItems,
    )..where((p) => p.tripId.equals(id))).go();
    await (_db.delete(_db.trips)..where((t) => t.id.equals(id))).go();
  });

  Future<TripPlan> savePlan({
    TripPlan? existing,
    required String tripId,
    required PlanKind kind,
    required String title,
    required DateTime startsAt,
    bool allDay = false,
    String place = '',
    String confirmation = '',
    String notes = '',
  }) async {
    final now = DateTime.now();
    final plan = TripPlan(
      id: existing?.id ?? randomHex(16),
      tripId: tripId,
      kind: kind,
      title: title,
      startsAt: allDay ? dayOf(startsAt) : startsAt,
      allDay: allDay,
      place: place,
      confirmation: confirmation,
      notes: notes,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await _db.into(_db.tripPlans).insertOnConflictUpdate(plan);
    return plan;
  }

  Future<void> restorePlan(TripPlan plan) =>
      _db.into(_db.tripPlans).insertOnConflictUpdate(plan);

  Future<void> deletePlan(String id) =>
      (_db.delete(_db.tripPlans)..where((p) => p.id.equals(id))).go();

  Future<PackingItem> addPackingItem(String tripId, String label) async {
    final now = DateTime.now();
    final item = PackingItem(
      id: randomHex(16),
      tripId: tripId,
      label: label,
      packed: false,
      createdAt: now,
      updatedAt: now,
    );
    await _db.into(_db.packingItems).insert(item);
    return item;
  }

  Future<int> addSuggestions(String tripId, TripKind kind) async {
    final existing = await (_db.select(
      _db.packingItems,
    )..where((p) => p.tripId.equals(tripId))).get();
    final labels = existing.map((p) => p.label.toLowerCase().trim()).toSet();
    final missing = [
      for (final label in kind.packing)
        if (!labels.contains(label.toLowerCase())) label,
    ];
    final now = DateTime.now();
    await _db.batch((batch) {
      for (var i = 0; i < missing.length; i++) {
        final at = now.add(Duration(microseconds: i));
        batch.insert(
          _db.packingItems,
          PackingItem(
            id: randomHex(16),
            tripId: tripId,
            label: missing[i],
            packed: false,
            createdAt: at,
            updatedAt: at,
          ),
        );
      }
    });
    return missing.length;
  }

  Future<void> setPacked(String id, bool packed) =>
      (_db.update(_db.packingItems)..where((p) => p.id.equals(id))).write(
        PackingItemsCompanion(
          packed: Value(packed),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> restorePackingItem(PackingItem item) =>
      _db.into(_db.packingItems).insertOnConflictUpdate(item);

  Future<void> deletePackingItem(String id) =>
      (_db.delete(_db.packingItems)..where((p) => p.id.equals(id))).go();

  Future<void> unpackAll(String tripId) =>
      (_db.update(
        _db.packingItems,
      )..where((p) => p.tripId.equals(tripId))).write(
        PackingItemsCompanion(
          packed: const Value(false),
          updatedAt: Value(DateTime.now()),
        ),
      );
}
