import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/widgets/empty_message.dart';
import '../../core/utils/date_format.dart';
import 'card_form_screen.dart';
import 'card_style.dart';
import 'expense_repository.dart';
import 'expense_widgets.dart';
import 'expenses_screen.dart';

class CardExpensesScreen extends StatefulWidget {
  const CardExpensesScreen({
    super.key,
    required this.repository,
    required this.cardId,
    required this.initialMonth,
  });

  final ExpenseRepository repository;
  final String cardId;
  final DateTime initialMonth;

  @override
  State<CardExpensesScreen> createState() => _CardExpensesScreenState();
}

class _CardExpensesScreenState extends State<CardExpensesScreen> {
  late final Stream<ExpenseBook> _book = widget.repository.watchBook();
  late DateTime _month = widget.initialMonth;
  bool _deleting = false;

  ExpenseRepository get _repo => widget.repository;

  Future<void> _edit(PaymentCard card) => Navigator.of(context).push(
    MaterialPageRoute<PaymentCard>(
      builder: (_) => CardFormScreen(repository: _repo, initial: card),
    ),
  );

  Future<void> _delete(PaymentCard card, int count) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar "${card.name}"?'),
        content: Text(
          count == 0
              ? 'Se eliminará la tarjeta. No se puede deshacer.'
              : 'También se eliminarán sus $count gastos registrados. '
                    'No se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _deleting = true);
    try {
      await _repo.deleteCard(card.id);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Tarjeta "${card.name}" eliminada')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _deleting = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar. Intenta de nuevo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return StreamBuilder<ExpenseBook>(
      stream: _book,
      builder: (context, snapshot) {
        final book = snapshot.data;
        final card = book?.card(widget.cardId);
        if (book == null || card == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: _deleting || book == null
                  ? const CircularProgressIndicator()
                  : const Text('Esta tarjeta ya no existe'),
            ),
          );
        }
        final charges = groupedCharges(book.charges(_month, cardId: card.id));
        final count = book.expenses.where((e) => e.cardId == card.id).length;
        final isCurrent = _month == monthOf(DateTime.now());

        return Scaffold(
          appBar: AppBar(
            title: Text(card.name),
            actions: [
              IconButton(
                tooltip: 'Editar tarjeta',
                onPressed: () => _edit(card),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Eliminar tarjeta',
                onPressed: () => _delete(card, count),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () =>
                openExpenseForm(context, _repo, book, cardId: card.id),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Gasto'),
          ),
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              96 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              MonthSwitcher(
                month: _month,
                onChanged: (month) => setState(() => _month = month),
              ),
              const SizedBox(height: 14),
              PaymentCardFace(
                card: card,
                total: book.total(_month, cardId: card.id),
                subtitle: isCurrent ? cardDatesText(card) : null,
              ),
              if (card.kind == CardKind.credit &&
                  (card.cutoffDay != null || card.paymentDay != null)) ...[
                const SizedBox(height: 12),
                _DatesRow(card: card),
              ],
              const SizedBox(height: 12),
              MonthSummary(book: book, month: _month, cardId: card.id),
              const SizedBox(height: 12),
              SpendingChart(
                history: book.history(_chartEnd(_month), cardId: card.id),
                selected: _month,
                onSelect: (month) => setState(() => _month = month),
                budget: card.monthlyBudget,
              ),
              if (charges.isNotEmpty) ...[
                const SizedBox(height: 12),
                CategoryBreakdown(
                  totals: book.byCategory(_month, cardId: card.id),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 22, bottom: 12),
                  child: Text(
                    'Movimientos',
                    style: textTheme.titleMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                ExpenseList(
                  charges: charges,
                  book: book,
                  showCard: false,
                  onEdit: (expense) =>
                      openExpenseForm(context, _repo, book, initial: expense),
                  onDelete: (expense) =>
                      deleteExpenseWithUndo(context, _repo, expense),
                ),
              ] else
                EmptyMessage(
                  icon: Icons.receipt_long_rounded,
                  title: 'Sin gastos en ${monthLabel(_month).toLowerCase()}',
                  body: 'Toca "Gasto" para registrar uno en esta tarjeta.',
                ),
            ],
          ),
        );
      },
    );
  }
}

DateTime _chartEnd(DateTime month) {
  final current = monthOf(DateTime.now());
  final diff = monthsBetween(month, current);
  return diff >= 0 && diff < 6 ? current : month;
}

class _DatesRow extends StatelessWidget {
  const _DatesRow({required this.card});

  final PaymentCard card;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final cutoff = card.cutoffDay;
    final payment = card.paymentDay;

    return Row(
      spacing: 12,
      children: [
        if (cutoff != null)
          Expanded(
            child: _DateBox(
              icon: Icons.content_cut_rounded,
              label: 'Próximo corte',
              date: CardDates.next(cutoff, today),
              days: CardDates.daysUntil(cutoff, today),
            ),
          ),
        if (payment != null)
          Expanded(
            child: _DateBox(
              icon: Icons.event_available_rounded,
              label: 'Pagar antes del',
              date: CardDates.next(payment, today),
              days: CardDates.daysUntil(payment, today),
            ),
          ),
      ],
    );
  }
}

class _DateBox extends StatelessWidget {
  const _DateBox({
    required this.icon,
    required this.label,
    required this.date,
    required this.days,
  });

  final IconData icon;
  final String label;
  final DateTime date;
  final int days;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final soon = days <= 3;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: soon ? Colors.amber.withValues(alpha: 0.16) : colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: soon ? Colors.amber.shade700 : colors.accent,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(color: colors.textSecondary),
          ),
          Text(
            formatDate(date),
            style: textTheme.titleSmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            switch (days) {
              0 => 'Hoy',
              1 => 'Mañana',
              _ => 'En $days días',
            },
            style: textTheme.bodySmall?.copyWith(
              color: soon ? Colors.amber.shade800 : colors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
