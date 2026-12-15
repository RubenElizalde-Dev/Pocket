import 'package:material_ui/material_ui.dart';

import '../../core/database/database_scope.dart';
import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/widgets/empty_message.dart';
import '../../core/utils/money.dart';
import 'card_expenses_screen.dart';
import 'card_form_screen.dart';
import 'expense_form_screen.dart';
import 'expense_repository.dart';
import 'expense_widgets.dart';
import 'subscriptions_screen.dart';

Future<void> openExpenseForm(
  BuildContext context,
  ExpenseRepository repository,
  ExpenseBook book, {
  String? cardId,
  CardExpense? initial,
}) async {
  final saved = await Navigator.of(context).push<CardExpense>(
    MaterialPageRoute(
      builder: (_) => ExpenseFormScreen(
        repository: repository,
        cards: book.cards,
        cardId: cardId,
        initial: initial,
      ),
    ),
  );
  if (saved == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          initial == null
              ? 'Gasto de ${formatMoney(saved.amount)} guardado'
              : 'Cambios guardados',
        ),
      ),
    );
}

Future<void> deleteExpenseWithUndo(
  BuildContext context,
  ExpenseRepository repository,
  CardExpense expense,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await repository.deleteExpense(expense.id);
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('No se pudo eliminar. Intenta de nuevo.')),
    );
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('"${expense.description}" se eliminó'),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () => repository.restoreExpense(expense),
        ),
      ),
    );
}

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  ExpenseRepository? _repository;
  Stream<ExpenseBook>? _book;
  DateTime _month = monthOf(DateTime.now());

  ExpenseRepository get _repo => _repository!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_repository == null) {
      _repository = ExpenseRepository(DatabaseScope.of(context));
      _book = _repo.watchBook();
      _repo.chargeDueSubscriptions().ignore();
    }
  }

  Future<void> _addCard() async {
    final card = await Navigator.of(context).push<PaymentCard>(
      MaterialPageRoute(builder: (_) => CardFormScreen(repository: _repo)),
    );
    if (card == null || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Tarjeta "${card.name}" agregada')));
  }

  void _openCard(PaymentCard card) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CardExpensesScreen(
          repository: _repo,
          cardId: card.id,
          initialMonth: _month,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ExpenseBook>(
      stream: _book,
      builder: (context, snapshot) {
        final book = snapshot.data;
        final hasCards = book != null && book.cards.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Gastos por tarjeta'),
            actions: [
              if (hasCards)
                IconButton(
                  tooltip: 'Agregar tarjeta',
                  onPressed: _addCard,
                  icon: const Icon(Icons.add_card_rounded),
                ),
            ],
          ),
          floatingActionButton: hasCards
              ? FloatingActionButton.extended(
                  onPressed: () => openExpenseForm(context, _repo, book),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Gasto'),
                )
              : null,
          body: snapshot.hasError
              ? const Center(
                  child: EmptyMessage(
                    icon: Icons.error_outline_rounded,
                    title: 'No se pudieron cargar tus gastos',
                    body: 'Cierra y vuelve a abrir esta pantalla.',
                  ),
                )
              : book == null
              ? const Center(child: CircularProgressIndicator())
              : !hasCards
              ? Center(
                  child: SingleChildScrollView(
                    child: EmptyMessage(
                      icon: Icons.credit_card_rounded,
                      title: 'Agrega tu primera tarjeta',
                      body:
                          'Registra tus tarjetas de crédito o débito y lleva '
                          'la cuenta de lo que gastas cada mes. Solo se piden '
                          'los últimos 4 dígitos para reconocerla.',
                      action: 'Agregar tarjeta',
                      onAction: _addCard,
                    ),
                  ),
                )
              : _Overview(
                  book: book,
                  month: _month,
                  onMonth: (month) => setState(() => _month = month),
                  onOpenCard: _openCard,
                  onSubscriptions: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SubscriptionsScreen(repository: _repo),
                    ),
                  ),
                  onEdit: (expense) =>
                      openExpenseForm(context, _repo, book, initial: expense),
                  onDelete: (expense) =>
                      deleteExpenseWithUndo(context, _repo, expense),
                ),
        );
      },
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({
    required this.book,
    required this.month,
    required this.onMonth,
    required this.onOpenCard,
    required this.onSubscriptions,
    required this.onEdit,
    required this.onDelete,
  });

  final ExpenseBook book;
  final DateTime month;
  final ValueChanged<DateTime> onMonth;
  final ValueChanged<PaymentCard> onOpenCard;
  final VoidCallback onSubscriptions;
  final ValueChanged<CardExpense> onEdit;
  final ValueChanged<CardExpense> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final charges = groupedCharges(book.charges(month));
    final isCurrent = month == monthOf(DateTime.now());

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Text(
        title,
        style: textTheme.titleMedium?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        96 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        MonthSwitcher(month: month, onChanged: onMonth),
        const SizedBox(height: 14),
        MonthSummary(book: book, month: month),
        const SizedBox(height: 12),
        SpendingChart(
          history: book.history(_chartEnd(month)),
          selected: month,
          onSelect: onMonth,
        ),
        const SizedBox(height: 12),
        SubscriptionsSummaryTile(
          subscriptions: book.subscriptions,
          onTap: onSubscriptions,
        ),
        section('Tus tarjetas'),
        for (final card in book.cards)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PaymentCardFace(
              card: card,
              total: book.total(month, cardId: card.id),
              subtitle: isCurrent
                  ? cardDatesText(card)
                  : _countText(book.charges(month, cardId: card.id).length),
              onTap: () => onOpenCard(card),
            ),
          ),
        if (charges.isNotEmpty) ...[
          const SizedBox(height: 10),
          CategoryBreakdown(totals: book.byCategory(month)),
          section('Movimientos'),
          ExpenseList(
            charges: charges,
            book: book,
            showCard: book.cards.length > 1,
            onEdit: onEdit,
            onDelete: onDelete,
          ),
        ] else
          EmptyMessage(
            icon: Icons.receipt_long_rounded,
            title: 'Sin gastos en ${monthLabel(month).toLowerCase()}',
            body: 'Toca "Gasto" para registrar uno.',
          ),
      ],
    );
  }

  static DateTime _chartEnd(DateTime month) {
    final current = monthOf(DateTime.now());
    final diff = monthsBetween(month, current);
    return diff >= 0 && diff < 6 ? current : month;
  }

  static String _countText(int count) => switch (count) {
    0 => 'Sin movimientos',
    1 => '1 movimiento',
    _ => '$count movimientos',
  };
}

class MonthSummary extends StatelessWidget {
  const MonthSummary({
    super.key,
    required this.book,
    required this.month,
    this.cardId,
  });

  final ExpenseBook book;
  final DateTime month;
  final String? cardId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final total = book.total(month, cardId: cardId);
    final previous = book.total(addMonths(month, -1), cardId: cardId);
    final pending = book.pendingInstallments(month, cardId: cardId);
    final change = previous == 0 ? null : (total - previous) * 100 / previous;

    String? compare() {
      if (change == null) return null;
      final rounded = change.abs().round();
      if (rounded == 0) return 'Igual que el mes pasado';
      return change > 0
          ? '$rounded% más que el mes pasado'
          : '$rounded% menos que el mes pasado';
    }

    final comparison = compare();

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: colors.hero,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gastaste en ${monthNames[month.month - 1].toLowerCase()}',
            style: textTheme.labelLarge?.copyWith(
              color: colors.onHero.withValues(alpha: 0.85),
              fontWeight: FontWeight.w700,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatMoney(total),
              style: textTheme.displaySmall?.copyWith(
                color: colors.onHero,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (comparison != null || pending > 0) const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (comparison != null)
                _Chip(
                  icon: change! > 0
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  label: comparison,
                ),
              if (pending > 0)
                _Chip(
                  icon: Icons.calendar_month_rounded,
                  label: 'Faltan ${formatMoney(pending)} en MSI',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(icon, size: 16, color: const Color(0xFFE86F1F)),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: const Color(0xFF12202F),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
