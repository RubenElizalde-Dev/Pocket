import 'package:drift/drift.dart';

import '../../core/database/pocket_database.dart';
import '../../core/utils/random_hex.dart';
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

class ExpenseBook {
  const ExpenseBook({required this.cards, required this.expenses});

  final List<PaymentCard> cards;
  final List<CardExpense> expenses;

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
      .customSelect('SELECT 1', readsFrom: {_db.paymentCards, _db.cardExpenses})
      .watch()
      .asyncMap((_) => load());

  Future<ExpenseBook> load() async {
    final cards = await (_db.select(
      _db.paymentCards,
    )..orderBy([(c) => OrderingTerm.asc(c.createdAt)])).get();
    final expenses = await _db.select(_db.cardExpenses).get();
    return ExpenseBook(cards: cards, expenses: expenses);
  }

  static Stream<int> watchCardCount(PocketDatabase db) {
    final count = db.paymentCards.id.count();
    return (db.selectOnly(
      db.paymentCards,
    )..addColumns([count])).map((row) => row.read(count) ?? 0).watchSingle();
  }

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
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await _db.into(_db.paymentCards).insertOnConflictUpdate(card);
    return card;
  }

  Future<void> deleteCard(String id) => _db.transaction(() async {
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
