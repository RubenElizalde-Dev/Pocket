import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/money.dart';
import 'expense_category.dart';
import 'expense_repository.dart';

const monthNames = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

String monthLabel(DateTime month) =>
    '${monthNames[month.month - 1]} ${month.year}';

String dayLabel(DateTime date, [DateTime? now]) {
  final today = now ?? DateTime.now();
  final start = DateTime(today.year, today.month, today.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = start.difference(day).inDays;
  if (diff == 0) return 'Hoy';
  if (diff == 1) return 'Ayer';
  return formatDate(date);
}

class PaymentCardFace extends StatelessWidget {
  const PaymentCardFace({
    super.key,
    required this.card,
    required this.total,
    this.subtitle,
    this.onTap,
  });

  final PaymentCard card;
  final int total;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = card.color;
    final budget = card.monthlyBudget;
    final ratio = budget == null || budget == 0 ? null : total / budget;
    final over = ratio != null && ratio > 1;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [style.color, style.deep],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                right: -40,
                top: -50,
                child: _Bubble(size: 150, alpha: 0.14),
              ),
              Positioned(
                right: 50,
                bottom: -70,
                child: _Bubble(size: 130, alpha: 0.10),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                [
                                  if (card.bank.isNotEmpty) card.bank,
                                  card.kind.label,
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          card.kind.icon,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Este mes',
                      style: textTheme.labelMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatMoney(total),
                        style: textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (ratio != null) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          minHeight: 7,
                          value: ratio.clamp(0, 1).toDouble(),
                          backgroundColor: Colors.white.withValues(alpha: 0.25),
                          color: over ? const Color(0xFFFFD1D1) : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        over
                            ? 'Te pasaste por ${formatMoney(total - budget!)} '
                                  'del presupuesto'
                            : 'Te quedan ${formatMoney(budget! - total)} de '
                                  '${formatMoney(budget, showCents: false)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            subtitle ?? '',
                            maxLines: 2,
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (card.lastDigits.isNotEmpty)
                          Text(
                            '•••• ${card.lastDigits}',
                            style: textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String? cardDatesText(PaymentCard card, [DateTime? now]) {
  final today = now ?? DateTime.now();
  final payment = card.paymentDay;
  final cutoff = card.cutoffDay;
  String inDays(int days) => switch (days) {
    0 => 'hoy',
    1 => 'mañana',
    _ => 'en $days días',
  };
  if (payment != null) {
    final days = CardDates.daysUntil(payment, today);
    return 'Pago ${inDays(days)} · día $payment';
  }
  if (cutoff != null) {
    final days = CardDates.daysUntil(cutoff, today);
    return 'Corte ${inDays(days)} · día $cutoff';
  }
  return null;
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: alpha),
        shape: BoxShape.circle,
      ),
    );
  }
}

class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.month,
    required this.onChanged,
  });

  final DateTime month;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final current = monthOf(DateTime.now());

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Mes anterior',
            onPressed: () => onChanged(addMonths(month, -1)),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: GestureDetector(
              onTap: month == current ? null : () => onChanged(current),
              child: Column(
                children: [
                  Text(
                    monthLabel(month),
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (month != current)
                    Text(
                      'Toca para volver a este mes',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Mes siguiente',
            onPressed: () => onChanged(addMonths(month, 1)),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

String shortMoney(int cents) {
  final pesos = cents / 100;
  String trim(double value) =>
      value.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  if (pesos >= 1000000) return '\$${trim(pesos / 1000000)}M';
  if (pesos >= 10000) return '\$${(pesos / 1000).round()}k';
  if (pesos >= 1000) return '\$${trim(pesos / 1000)}k';
  return '\$${pesos.round()}';
}

class SpendingChart extends StatelessWidget {
  const SpendingChart({
    super.key,
    required this.history,
    required this.selected,
    required this.onSelect,
    this.budget,
  });

  final List<MonthTotal> history;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;
  final int? budget;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final withData = history.where((m) => m.amount > 0).toList();
    final average = withData.isEmpty
        ? 0
        : withData.fold(0, (sum, m) => sum + m.amount) ~/ withData.length;
    final limit = budget;
    final top = [
      for (final m in history) m.amount,
      ?limit,
    ].fold(1, (a, b) => a > b ? a : b);
    const barArea = 120.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Últimos 6 meses',
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (average > 0)
                Text(
                  'Promedio ${formatMoney(average, showCents: false)}',
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: barArea + 44,
            child: Stack(
              children: [
                if (limit != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 22 + barArea * limit / top,
                    child: Container(
                      height: 1.5,
                      color: Colors.red.shade300.withValues(alpha: 0.7),
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final m in history)
                      Expanded(
                        child: _Bar(
                          total: m,
                          height: m.amount == 0
                              ? 4
                              : (barArea * m.amount / top).clamp(6, barArea),
                          selected: m.month == selected,
                          over: limit != null && m.amount > limit,
                          onTap: () => onSelect(m.month),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (limit != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                spacing: 6,
                children: [
                  Container(width: 14, height: 2, color: Colors.red.shade300),
                  Text(
                    'Presupuesto ${formatMoney(limit, showCents: false)}',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.total,
    required this.height,
    required this.selected,
    required this.over,
    required this.onTap,
  });

  final MonthTotal total;
  final double height;
  final bool selected;
  final bool over;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final color = over
        ? Colors.red.shade400
        : selected
        ? colors.button
        : colors.button.withValues(alpha: 0.35);
    final labelStyle = textTheme.labelSmall?.copyWith(
      color: selected ? colors.textPrimary : colors.textSecondary,
      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
    );

    return Semantics(
      button: true,
      selected: selected,
      label:
          '${monthNames[total.month.month - 1]}: ${formatMoney(total.amount)}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                total.amount == 0 ? '' : shortMoney(total.amount),
                maxLines: 1,
                style: labelStyle,
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 7),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                monthNames[total.month.month - 1].substring(0, 3),
                style: labelStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryBreakdown extends StatelessWidget {
  const CategoryBreakdown({super.key, required this.totals});

  final Map<ExpenseCategory, int> totals;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final sum = totals.values.fold(0, (a, b) => a + b);
    if (sum == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'En qué se fue',
            style: textTheme.titleSmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in totals.entries)
                    Expanded(
                      flex: (entry.value * 1000 ~/ sum).clamp(1, 1000),
                      child: ColoredBox(color: entry.key.color),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final entry in totals.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Icon(entry.key.icon, size: 18, color: entry.key.color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      entry.key.label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${(entry.value * 100 / sum).round()}%',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatMoney(entry.value),
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.charge,
    this.card,
    required this.onTap,
    required this.onDelete,
  });

  final MonthlyCharge charge;
  final PaymentCard? card;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final expense = charge.expense;
    final category = expense.category;
    final details = [
      if (card != null) card!.name,
      if (charge.isInstallment)
        'Mes ${charge.number} de ${expense.installments} · '
            'total ${formatMoney(expense.amount)}'
      else if (expense.subscriptionId != null)
        'Cobro automático'
      else
        category.label,
    ].join(' · ');

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        onLongPress: onDelete,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(category.icon, color: category.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMoney(charge.amount),
                    style: textTheme.titleSmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (charge.isInstallment)
                    Text(
                      'MSI',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
              PopupMenuButton<bool>(
                tooltip: 'Opciones',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: colors.textSecondary,
                  size: 20,
                ),
                onSelected: (edit) => edit ? onTap() : onDelete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: true, child: Text('Editar')),
                  PopupMenuItem(value: false, child: Text('Eliminar')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ExpenseList extends StatelessWidget {
  const ExpenseList({
    super.key,
    required this.charges,
    required this.book,
    required this.showCard,
    required this.onEdit,
    required this.onDelete,
  });

  final List<MonthlyCharge> charges;
  final ExpenseBook book;
  final bool showCard;
  final ValueChanged<CardExpense> onEdit;
  final ValueChanged<CardExpense> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final children = <Widget>[];
    String? lastDay;
    for (final charge in charges) {
      final day = charge.isInstallment
          ? 'Meses sin intereses'
          : dayLabel(charge.expense.spentAt);
      if (day != lastDay) {
        children.add(
          Padding(
            padding: EdgeInsets.only(top: lastDay == null ? 0 : 14, bottom: 8),
            child: Text(
              day,
              style: textTheme.labelLarge?.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        );
        lastDay = day;
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ExpenseTile(
            charge: charge,
            card: showCard ? book.card(charge.expense.cardId) : null,
            onTap: () => onEdit(charge.expense),
            onDelete: () => onDelete(charge.expense),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

List<MonthlyCharge> groupedCharges(List<MonthlyCharge> charges) => [
  ...charges.where((c) => !c.isInstallment),
  ...charges.where((c) => c.isInstallment),
];
