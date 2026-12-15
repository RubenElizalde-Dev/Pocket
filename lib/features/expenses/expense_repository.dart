import 'package:drift/drift.dart';

import '../../core/database/pocket_database.dart';
import '../../core/utils/random_hex.dart';
import '../reminders/reminder_repository.dart';
import '../reminders/reminder_style.dart';
import 'card_style.dart';
import 'expense_category.dart';

DateTime monthOf(DateTime date) => DateTime(date.year, date.month);

DateTime addMonths(DateTime month, int count) =>
    DateTime(month.year, month.month + count);

int monthsBetween(DateTime from, DateTime to) =>
    (to.year - from.year) * 12 + to.month - from.month;

class MonthlyCharge {
  const MonthlyCharge({
    required this.expense,
    required this.amount,
    required this.number,
  });

  final CardExpense expense;
  final int amount;
  final int number;

  bool get isInstallment => expense.installments > 1;
}

DateTime dayInMonth(DateTime month, int day) {
  final last = DateTime(month.year, month.month + 1, 0).day;
  return DateTime(month.year, month.month, day > last ? last : day);
}

abstract final class SubscriptionSchedule {
  static DateTime _today(DateTime now) =>
      DateTime(now.year, now.month, now.day);

  static DateTime chargeIn(Subscription sub, DateTime month) =>
      dayInMonth(month, sub.chargeDay);

  static List<DateTime> dueMonths(Subscription sub, DateTime now) {
    if (!sub.active) return const [];
    final today = _today(now);
    final through = sub.chargedThrough;
    var month = through == null
        ? monthOf(sub.firstChargeAt)
        : addMonths(monthOf(through), 1);
    final first = monthOf(sub.firstChargeAt);
    if (month.isBefore(first)) month = first;
    final result = <DateTime>[];
    while (!chargeIn(sub, month).isAfter(today) && result.length < 24) {
      result.add(month);
      month = addMonths(month, 1);
    }
    return result;
  }

  static DateTime? next(Subscription sub, DateTime now) {
    if (!sub.active) return null;
    final today = _today(now);
    var month = monthOf(today);
    final through = sub.chargedThrough;
    if (through != null && !monthOf(through).isBefore(month)) {
      month = addMonths(monthOf(through), 1);
    }
    final first = monthOf(sub.firstChargeAt);
    if (month.isBefore(first)) month = first;
    var date = chargeIn(sub, month);
    if (date.isBefore(today)) date = chargeIn(sub, addMonths(month, 1));
    return date;
  }

  static String expenseId(Subscription sub, DateTime month) =>
      'sub-${sub.id}-${month.year}${month.month.toString().padLeft(2, '0')}';

  static int monthlyTotal(Iterable<Subscription> subs) =>
      subs.where((s) => s.active).fold(0, (sum, s) => sum + s.amount);
}

class MonthTotal {
  const MonthTotal(this.month, this.amount);

  final DateTime month;
  final int amount;
}

class ExpenseBook {
  const ExpenseBook({
    required this.cards,
    required this.expenses,
    this.subscriptions = const [],
  });

  final List<PaymentCard> cards;
  final List<CardExpense> expenses;
  final List<Subscription> subscriptions;

  List<MonthTotal> history(DateTime month, {String? cardId, int count = 6}) => [
    for (var i = count - 1; i >= 0; i--)
      MonthTotal(
        addMonths(month, -i),
        total(addMonths(month, -i), cardId: cardId),
      ),
  ];

  List<Subscription> subscriptionsFor(String cardId) =>
      subscriptions.where((s) => s.cardId == cardId).toList();

  static int installmentAmount(CardExpense expense, int number) {
    final count = expense.installments < 1 ? 1 : expense.installments;
    final base = expense.amount ~/ count;
    return number == 1 ? base + expense.amount % count : base;
  }

  static MonthlyCharge? chargeIn(CardExpense expense, DateTime month) {
    final index = monthsBetween(monthOf(expense.spentAt), monthOf(month));
    final count = expense.installments < 1 ? 1 : expense.installments;
    if (index < 0 || index >= count) return null;
    return MonthlyCharge(
      expense: expense,
      amount: installmentAmount(expense, index + 1),
      number: index + 1,
    );
  }

  PaymentCard? card(String id) {
    for (final card in cards) {
      if (card.id == id) return card;
    }
    return null;
  }

  List<MonthlyCharge> charges(DateTime month, {String? cardId}) {
    final result = <MonthlyCharge>[
      for (final expense in expenses)
        if (cardId == null || expense.cardId == cardId)
          ?chargeIn(expense, month),
    ];
    result.sort((a, b) {
      final byDate = b.expense.spentAt.compareTo(a.expense.spentAt);
      return byDate != 0
          ? byDate
          : b.expense.createdAt.compareTo(a.expense.createdAt);
    });
    return result;
  }

  int total(DateTime month, {String? cardId}) => charges(
    month,
    cardId: cardId,
  ).fold(0, (sum, charge) => sum + charge.amount);

  Map<ExpenseCategory, int> byCategory(DateTime month, {String? cardId}) {
    final totals = <ExpenseCategory, int>{};
    for (final charge in charges(month, cardId: cardId)) {
      totals.update(
        charge.expense.category,
        (value) => value + charge.amount,
        ifAbsent: () => charge.amount,
      );
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  int pendingInstallments(DateTime month, {String? cardId}) {
    var pending = 0;
    for (final expense in expenses) {
      if (cardId != null && expense.cardId != cardId) continue;
      if (expense.installments <= 1) continue;
      final index = monthsBetween(monthOf(expense.spentAt), monthOf(month));
      for (var n = index + 2; n <= expense.installments; n++) {
        if (n >= 1) pending += installmentAmount(expense, n);
      }
    }
    return pending;
  }
}

class CardDates {
  static DateTime next(int day, DateTime today) {
    DateTime on(int year, int month) {
      final last = DateTime(year, month + 1, 0).day;
      return DateTime(year, month, day > last ? last : day);
    }

    final start = DateTime(today.year, today.month, today.day);
    final thisMonth = on(today.year, today.month);
    return thisMonth.isBefore(start)
        ? on(today.year, today.month + 1)
        : thisMonth;
  }

  static int daysUntil(int day, DateTime today) => next(
    day,
    today,
  ).difference(DateTime(today.year, today.month, today.day)).inDays;
}

class ExpenseRepository {
  const ExpenseRepository(this._db);

  final PocketDatabase _db;

  Stream<ExpenseBook> watchBook() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.paymentCards, _db.cardExpenses, _db.subscriptions},
      )
      .watch()
      .asyncMap((_) => load());

  Future<ExpenseBook> load() async {
    final cards = await (_db.select(
      _db.paymentCards,
    )..orderBy([(c) => OrderingTerm.asc(c.createdAt)])).get();
    final expenses = await _db.select(_db.cardExpenses).get();
    final subscriptions = await (_db.select(
      _db.subscriptions,
    )..orderBy([(s) => OrderingTerm.asc(s.name)])).get();
    return ExpenseBook(
      cards: cards,
      expenses: expenses,
      subscriptions: subscriptions,
    );
  }

  static String paymentReminderId(String cardId) => 'card-$cardId';

  static String paymentReminderTitle(String name) {
    final clean = name.trim();
    return clean.toLowerCase().startsWith('tarjeta') ? clean : 'Tarjeta $clean';
  }

  Future<void> _syncPaymentReminder(PaymentCard card) async {
    final day = card.paymentDay;
    final existing = await (_db.select(
      _db.reminders,
    )..where((r) => r.cardId.equals(card.id))).getSingleOrNull();
    if (card.kind != CardKind.credit || day == null || !card.paymentAlert) {
      if (existing != null) {
        await (_db.delete(
          _db.reminders,
        )..where((r) => r.cardId.equals(card.id))).go();
      }
      return;
    }
    final now = DateTime.now();
    await _db
        .into(_db.reminders)
        .insertOnConflictUpdate(
          Reminder(
            id: existing?.id ?? paymentReminderId(card.id),
            title: paymentReminderTitle(card.name),
            kind: ReminderKind.payment,
            startsAt: DateTime(2000, 1, day, 9),
            repeat: ReminderRepeat.monthly,
            advanceDays:
                existing?.advanceDays ??
                ReminderSchedule.encodeAdvance(const [0, 3]),
            knowsYear: false,
            enabled: existing?.enabled ?? true,
            notes: '',
            cardId: card.id,
            createdAt: existing?.createdAt ?? now,
            updatedAt: now,
          ),
        );
  }

  Future<void> refresh([DateTime? now]) async {
    final cards = await _db.select(_db.paymentCards).get();
    for (final card in cards) {
      final existing = await (_db.select(
        _db.reminders,
      )..where((r) => r.cardId.equals(card.id))).getSingleOrNull();
      final wanted =
          card.kind == CardKind.credit &&
          card.paymentDay != null &&
          card.paymentAlert;
      final upToDate =
          existing != null &&
          existing.title == paymentReminderTitle(card.name) &&
          existing.startsAt.day == card.paymentDay;
      if (wanted != (existing != null) || (wanted && !upToDate)) {
        await _syncPaymentReminder(card);
      }
    }
    await chargeDueSubscriptions(now);
  }

  Future<int> chargeDueSubscriptions([DateTime? now]) async {
    final today = now ?? DateTime.now();
    final subs = await (_db.select(
      _db.subscriptions,
    )..where((s) => s.active.equals(true))).get();
    var created = 0;
    for (final sub in subs) {
      final months = SubscriptionSchedule.dueMonths(sub, today);
      if (months.isEmpty) continue;
      await _db.transaction(() async {
        for (final month in months) {
          created +=
              await _db
                      .into(_db.cardExpenses)
                      .insert(
                        CardExpense(
                          id: SubscriptionSchedule.expenseId(sub, month),
                          cardId: sub.cardId,
                          amount: sub.amount,
                          description: sub.name,
                          category: sub.category,
                          spentAt: SubscriptionSchedule.chargeIn(sub, month),
                          installments: 1,
                          notes: '',
                          subscriptionId: sub.id,
                          createdAt: today,
                          updatedAt: today,
                        ),
                        mode: InsertMode.insertOrIgnore,
                      ) >
                  0
              ? 1
              : 0;
        }
        await (_db.update(
          _db.subscriptions,
        )..where((s) => s.id.equals(sub.id))).write(
          SubscriptionsCompanion(
            chargedThrough: Value(months.last),
            updatedAt: Value(today),
          ),
        );
      });
    }
    return created;
  }

  Future<Subscription> saveSubscription({
    Subscription? existing,
    required String cardId,
    required String name,
    required int amount,
    required ExpenseCategory category,
    required int day,
    bool chargedThisMonth = false,
    DateTime? now,
  }) async {
    final today = now ?? DateTime.now();
    final month = monthOf(today);
    final DateTime firstChargeAt;
    if (existing == null) {
      final thisMonth = dayInMonth(month, day);
      final passed = !thisMonth.isAfter(
        DateTime(today.year, today.month, today.day),
      );
      firstChargeAt = passed && !chargedThisMonth
          ? dayInMonth(addMonths(month, 1), day)
          : thisMonth;
    } else {
      firstChargeAt = dayInMonth(monthOf(existing.firstChargeAt), day);
    }
    final sub = Subscription(
      id: existing?.id ?? randomHex(16),
      cardId: cardId,
      name: name,
      amount: amount,
      category: category,
      chargeDay: day,
      firstChargeAt: firstChargeAt,
      chargedThrough: existing?.chargedThrough,
      active: existing?.active ?? true,
      createdAt: existing?.createdAt ?? today,
      updatedAt: today,
    );
    await _db.into(_db.subscriptions).insertOnConflictUpdate(sub);
    await chargeDueSubscriptions(today);
    return sub;
  }

  Future<void> setSubscriptionActive(
    Subscription sub,
    bool active, [
    DateTime? now,
  ]) async {
    final today = now ?? DateTime.now();
    var through = sub.chargedThrough;
    if (active && !sub.active) {
      final month = monthOf(today);
      final passed = !SubscriptionSchedule.chargeIn(
        sub,
        month,
      ).isAfter(DateTime(today.year, today.month, today.day));
      final skipTo = passed ? month : addMonths(month, -1);
      if (through == null || through.isBefore(skipTo)) through = skipTo;
    }
    await (_db.update(
      _db.subscriptions,
    )..where((s) => s.id.equals(sub.id))).write(
      SubscriptionsCompanion(
        active: Value(active),
        chargedThrough: Value(through),
        updatedAt: Value(today),
      ),
    );
  }

  Future<void> deleteSubscription(String id) =>
      (_db.delete(_db.subscriptions)..where((s) => s.id.equals(id))).go();

  Future<PaymentCard> saveCard({
    PaymentCard? existing,
    required String name,
    required String bank,
    required String lastDigits,
    required CardKind kind,
    required CardColor color,
    int? cutoffDay,
    int? paymentDay,
    int? monthlyBudget,
    bool paymentAlert = true,
  }) async {
    final now = DateTime.now();
    final card = PaymentCard(
      id: existing?.id ?? randomHex(16),
      name: name,
      bank: bank,
      lastDigits: lastDigits,
      kind: kind,
      color: color,
      cutoffDay: cutoffDay,
      paymentDay: paymentDay,
      monthlyBudget: monthlyBudget,
      paymentAlert: paymentAlert,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await _db.transaction(() async {
      await _db.into(_db.paymentCards).insertOnConflictUpdate(card);
      await _syncPaymentReminder(card);
    });
    return card;
  }

  Future<void> deleteCard(String id) => _db.transaction(() async {
    await (_db.delete(
      _db.subscriptions,
    )..where((s) => s.cardId.equals(id))).go();
    await (_db.delete(_db.reminders)..where((r) => r.cardId.equals(id))).go();
    await (_db.delete(
      _db.cardExpenses,
    )..where((e) => e.cardId.equals(id))).go();
    await (_db.delete(_db.paymentCards)..where((c) => c.id.equals(id))).go();
  });

  Future<CardExpense> saveExpense({
    CardExpense? existing,
    required String cardId,
    required int amount,
    required String description,
    required ExpenseCategory category,
    required DateTime spentAt,
    int installments = 1,
    String notes = '',
  }) async {
    final now = DateTime.now();
    final expense = CardExpense(
      id: existing?.id ?? randomHex(16),
      cardId: cardId,
      amount: amount,
      description: description,
      category: category,
      spentAt: spentAt,
      installments: installments < 1 ? 1 : installments,
      notes: notes,
      subscriptionId: existing?.subscriptionId,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await _db.into(_db.cardExpenses).insertOnConflictUpdate(expense);
    return expense;
  }

  Future<void> restoreExpense(CardExpense expense) =>
      _db.into(_db.cardExpenses).insertOnConflictUpdate(expense);

  Future<void> deleteExpense(String id) =>
      (_db.delete(_db.cardExpenses)..where((e) => e.id.equals(id))).go();
}
