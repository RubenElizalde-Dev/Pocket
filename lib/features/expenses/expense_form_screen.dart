import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/money.dart';
import 'card_style.dart';
import 'expense_category.dart';
import 'expense_repository.dart';
import 'money_input_formatter.dart';

class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({
    super.key,
    required this.repository,
    required this.cards,
    this.cardId,
    this.initial,
  });

  final ExpenseRepository repository;
  final List<PaymentCard> cards;
  final String? cardId;
  final CardExpense? initial;

  static const installmentOptions = [1, 3, 6, 9, 12, 18, 24];

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.initial == null ? '' : centsToInput(widget.initial!.amount),
  );
  late final _description = TextEditingController(
    text: widget.initial?.description,
  );
  late final _notes = TextEditingController(text: widget.initial?.notes);
  late String _cardId =
      widget.initial?.cardId ?? widget.cardId ?? widget.cards.first.id;
  late ExpenseCategory? _category = widget.initial?.category;
  late bool _categoryChosen = widget.initial != null;
  late DateTime _date = widget.initial?.spentAt ?? DateTime.now();
  late int _installments = widget.initial?.installments ?? 1;
  bool _saving = false;

  PaymentCard? get _card {
    for (final card in widget.cards) {
      if (card.id == _cardId) return card;
    }
    return null;
  }

  bool get _isCredit => _card?.kind == CardKind.credit;

  @override
  void initState() {
    super.initState();
    _description.addListener(() {
      if (_categoryChosen) return;
      final suggested = ExpenseCategory.suggest(_description.text);
      if (suggested != _category) setState(() => _category = suggested);
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1, 12, 31),
      helpText: 'Fecha del gasto',
    );
    if (picked == null) return;
    setState(() => _date = DateTime(picked.year, picked.month, picked.day, 12));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      final expense = await widget.repository.saveExpense(
        existing: widget.initial,
        cardId: _cardId,
        amount: parseMoney(_amount.text)!,
        description: _description.text.trim(),
        category: _category ?? ExpenseCategory.other,
        spentAt: _date,
        installments: _isCredit ? _installments : 1,
        notes: _notes.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(expense);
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
    final amount = parseMoney(_amount.text) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial == null ? 'Nuevo gasto' : 'Editar gasto'),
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
                      controller: _amount,
                      autofocus: widget.initial == null,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [MoneyInputFormatter()],
                      textAlign: TextAlign.center,
                      onChanged: (_) => setState(() {}),
                      style: textTheme.headlineMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                      decoration: const InputDecoration(
                        hintText: '0.00',
                        prefixText: '\$ ',
                        labelText: '¿Cuánto fue?',
                      ),
                      validator: (v) => (parseMoney(v ?? '') ?? 0) <= 0
                          ? 'Escribe el monto'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _description,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        hintText: 'Súper, gasolina, Netflix…',
                        prefixIcon: Icon(Icons.edit_note_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Escribe en qué fue'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _cardId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Tarjeta',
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
                    Material(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        leading: const Icon(Icons.event_rounded),
                        title: const Text('Fecha'),
                        subtitle: Text(formatDate(_date)),
                        trailing: const Icon(Icons.edit_calendar_rounded),
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Categoría',
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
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
                            label: Text(
                              category == _category && !_categoryChosen
                                  ? '${category.label} · sugerida'
                                  : category.label,
                            ),
                            selected: category == _category,
                            onSelected: (_) => setState(() {
                              _category = category;
                              _categoryChosen = true;
                            }),
                          ),
                      ],
                    ),
                    if (_isCredit) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Meses sin intereses',
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final n in ExpenseFormScreen.installmentOptions)
                            ChoiceChip(
                              label: Text(n == 1 ? 'De contado' : '$n meses'),
                              selected: n == _installments,
                              onSelected: (_) =>
                                  setState(() => _installments = n),
                            ),
                        ],
                      ),
                      if (_installments > 1 && amount > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            'Pagarás ${formatMoney(amount ~/ _installments)} '
                            'al mes durante $_installments meses.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _notes,
                      minLines: 2,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Notas (opcional)',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes_rounded),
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
                    widget.initial == null
                        ? 'Guardar gasto'
                        : 'Guardar cambios',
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
