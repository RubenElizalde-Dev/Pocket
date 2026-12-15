import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/money.dart';
import 'expense_category.dart';
import 'expense_repository.dart';
import 'money_input_formatter.dart';

const subscriptionSuggestions = [
  'Netflix',
  'Spotify',
  'YouTube Premium',
  'Disney+',
  'Max',
  'Prime Video',
  'Apple Music',
  'iCloud',
  'Google One',
  'Xbox Game Pass',
  'Gimnasio',
  'Internet',
  'Celular',
];

class SubscriptionFormScreen extends StatefulWidget {
  const SubscriptionFormScreen({
    super.key,
    required this.repository,
    required this.cards,
    this.initial,
  });

  final ExpenseRepository repository;
  final List<PaymentCard> cards;
  final Subscription? initial;

  @override
  State<SubscriptionFormScreen> createState() => _SubscriptionFormScreenState();
}

class _SubscriptionFormScreenState extends State<SubscriptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _amount = TextEditingController(
    text: widget.initial == null ? '' : centsToInput(widget.initial!.amount),
  );
  late String _cardId = widget.initial?.cardId ?? widget.cards.first.id;
  late ExpenseCategory _category =
      widget.initial?.category ?? ExpenseCategory.subscriptions;
  late int _day = widget.initial?.chargeDay ?? DateTime.now().day;
  bool _chargedThisMonth = true;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  bool get _dayPassed {
    final now = DateTime.now();
    return !dayInMonth(
      monthOf(now),
      _day,
    ).isAfter(DateTime(now.year, now.month, now.day));
  }

  DateTime get _nextCharge {
    final now = DateTime.now();
    final month = monthOf(now);
    if (widget.initial == null) {
      return _dayPassed && !_chargedThisMonth
          ? dayInMonth(addMonths(month, 1), _day)
          : dayInMonth(month, _day);
    }
    final preview = widget.initial!.copyWith(chargeDay: _day);
    return SubscriptionSchedule.next(preview, now) ?? dayInMonth(month, _day);
  }

  void _pickSuggestion(String name) {
    setState(() {
      _name.text = name;
      if (name == 'Gimnasio') {
        _category = ExpenseCategory.health;
      } else if (name == 'Internet' || name == 'Celular') {
        _category = ExpenseCategory.services;
      } else {
        _category = ExpenseCategory.subscriptions;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      final sub = await widget.repository.saveSubscription(
        existing: widget.initial,
        cardId: _cardId,
        name: _name.text.trim(),
        amount: parseMoney(_amount.text) ?? 0,
        category: _category,
        day: _day,
        chargedThisMonth: _chargedThisMonth,
      );
      if (mounted) Navigator.of(context).pop(sub);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar. Intenta de nuevo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isNew = widget.initial == null;
    final amount = parseMoney(_amount.text) ?? 0;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        text,
        style: textTheme.titleSmall?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'Nueva suscripción' : 'Editar suscripción'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    TextFormField(
                      controller: _name,
                      autofocus: isNew,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: '¿Qué pagas cada mes?',
                        hintText: 'Netflix, Spotify, gimnasio…',
                        prefixIcon: Icon(Icons.autorenew_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Escribe el nombre'
                          : null,
                    ),
                    if (isNew) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final name in subscriptionSuggestions)
                            ActionChip(
                              label: Text(name),
                              onPressed: () => _pickSuggestion(name),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [MoneyInputFormatter()],
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Cuánto te cobran al mes',
                        prefixText: '\$ ',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                      validator: (v) => (parseMoney(v ?? '') ?? 0) <= 0
                          ? 'Escribe el monto'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _cardId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Se cobra a la tarjeta',
                        prefixIcon: Icon(Icons.credit_card_rounded),
                      ),
                      items: [
                        for (final card in widget.cards)
                          DropdownMenuItem(
                            value: card.id,
                            child: Row(
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: card.color.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    card.lastDigits.isEmpty
                                        ? card.name
                                        : '${card.name} · ${card.lastDigits}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (id) {
                        if (id != null) setState(() => _cardId = id);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      initialValue: _day,
                      decoration: const InputDecoration(
                        labelText: 'Día del mes en que te cobran',
                        prefixIcon: Icon(Icons.event_repeat_rounded),
                      ),
                      menuMaxHeight: 320,
                      items: [
                        for (var d = 1; d <= 31; d++)
                          DropdownMenuItem(value: d, child: Text('Día $d')),
                      ],
                      onChanged: (d) {
                        if (d != null) setState(() => _day = d);
                      },
                    ),
                    if (_day > 28)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                        child: Text(
                          'En los meses más cortos se registra el último día.',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    if (isNew && _dayPassed)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _chargedThisMonth,
                        onChanged: (v) => setState(() => _chargedThisMonth = v),
                        title: const Text('Ya me cobraron este mes'),
                        subtitle: const Text(
                          'Se registra también el cobro de este mes.',
                        ),
                      ),
                    heading('Categoría'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final category in ExpenseCategory.values)
                          ChoiceChip(
                            avatar: Icon(
                              category.icon,
                              size: 18,
                              color: category == _category
                                  ? null
                                  : category.color,
                            ),
                            label: Text(category.label),
                            selected: category == _category,
                            onSelected: (_) =>
                                setState(() => _category = category),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: colors.accent,
                          ),
                          Expanded(
                            child: Text(
                              'Pocket lo registrará solo cada mes como gasto. '
                              'Próximo cobro: ${formatLongDate(_nextCharge)}'
                              '${amount > 0 ? ' · ${formatMoney(amount)}' : ''}. '
                              'Al año son ${formatMoney(amount * 12)}.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(
                    isNew ? 'Guardar suscripción' : 'Guardar cambios',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
