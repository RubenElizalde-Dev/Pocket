import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/money.dart';
import '../reminders/reminder_notifications.dart';
import 'card_style.dart';
import 'expense_repository.dart';
import 'money_input_formatter.dart';

class CardFormScreen extends StatefulWidget {
  const CardFormScreen({super.key, required this.repository, this.initial});

  final ExpenseRepository repository;
  final PaymentCard? initial;

  @override
  State<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _bank = TextEditingController(text: widget.initial?.bank);
  late final _digits = TextEditingController(text: widget.initial?.lastDigits);
  late final _budget = TextEditingController(
    text: widget.initial?.monthlyBudget == null
        ? ''
        : centsToInput(widget.initial!.monthlyBudget!),
  );
  late CardKind _kind = widget.initial?.kind ?? CardKind.credit;
  late CardColor _color = widget.initial?.color ?? CardColor.orange;
  late int? _cutoff = widget.initial?.cutoffDay;
  late int? _payment = widget.initial?.paymentDay;
  late bool _paymentAlert = widget.initial?.paymentAlert ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _bank.dispose();
    _digits.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      final budget = parseMoney(_budget.text);
      final card = await widget.repository.saveCard(
        existing: widget.initial,
        name: _name.text.trim(),
        bank: _bank.text.trim(),
        lastDigits: _digits.text.trim(),
        kind: _kind,
        color: _color,
        cutoffDay: _kind == CardKind.credit ? _cutoff : null,
        paymentDay: _kind == CardKind.credit ? _payment : null,
        monthlyBudget: budget == null || budget == 0 ? null : budget,
        paymentAlert: _paymentAlert,
      );
      if (_kind == CardKind.credit && _payment != null && _paymentAlert) {
        await ReminderNotifications.instance.requestPermission();
      }
      if (mounted) Navigator.of(context).pop(card);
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? 'Nueva tarjeta' : 'Editar tarjeta',
        ),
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
                    _Preview(
                      name: _name.text,
                      bank: _bank.text,
                      digits: _digits.text,
                      kind: _kind,
                      color: _color,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la tarjeta',
                        hintText: 'Oro, Nu, Platino…',
                        prefixIcon: Icon(Icons.label_outline_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ponle un nombre'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _bank,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Banco (opcional)',
                        hintText: 'BBVA, Santander, Banorte…',
                        prefixIcon: Icon(Icons.account_balance_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _digits,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Últimos 4 dígitos (opcional)',
                        helperText:
                            'Solo para reconocerla. Nunca guardes el número '
                            'completo ni el CVV.',
                        helperMaxLines: 2,
                        prefixIcon: Icon(Icons.pin_outlined),
                      ),
                      validator: (v) {
                        final text = v?.trim() ?? '';
                        return text.isEmpty || text.length == 4
                            ? null
                            : 'Escribe 4 dígitos o déjalo vacío';
                      },
                    ),
                    const SizedBox(height: 14),
                    SegmentedButton<CardKind>(
                      segments: [
                        for (final kind in CardKind.values)
                          ButtonSegment(
                            value: kind,
                            icon: Icon(kind.icon),
                            label: Text(kind.label),
                          ),
                      ],
                      selected: {_kind},
                      onSelectionChanged: (value) =>
                          setState(() => _kind = value.first),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Color',
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final color in CardColor.values)
                          _ColorDot(
                            color: color,
                            selected: color == _color,
                            onTap: () => setState(() => _color = color),
                          ),
                      ],
                    ),
                    if (_kind == CardKind.credit) ...[
                      const SizedBox(height: 20),
                      Row(
                        spacing: 12,
                        children: [
                          Expanded(
                            child: _DayField(
                              label: 'Día de corte',
                              icon: Icons.content_cut_rounded,
                              value: _cutoff,
                              onChanged: (v) => setState(() => _cutoff = v),
                            ),
                          ),
                          Expanded(
                            child: _DayField(
                              label: 'Día de pago',
                              icon: Icons.event_available_rounded,
                              value: _payment,
                              onChanged: (v) => setState(() => _payment = v),
                            ),
                          ),
                        ],
                      ),
                      if (_payment != null) ...[
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _paymentAlert,
                          onChanged: (v) => setState(() => _paymentAlert = v),
                          secondary: const Icon(
                            Icons.notifications_active_outlined,
                          ),
                          title: const Text('Avisarme del pago'),
                          subtitle: Text(
                            'Cada mes, 3 días antes y el día $_payment a las '
                            '9:00 a. m.',
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _budget,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [MoneyInputFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Presupuesto al mes (opcional)',
                        prefixText: '\$ ',
                        helperText: 'Te avisamos cuánto te queda cada mes.',
                        prefixIcon: Icon(Icons.savings_outlined),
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
                        ? 'Guardar tarjeta'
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

class _Preview extends StatelessWidget {
  const _Preview({
    required this.name,
    required this.bank,
    required this.digits,
    required this.kind,
    required this.color,
  });

  final String name;
  final String bank;
  final String digits;
  final CardKind kind;
  final CardColor color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AspectRatio(
      aspectRatio: 1.9,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.color, color.deep],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    bank.trim().isEmpty ? kind.label : bank.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(kind.icon, color: Colors.white),
              ],
            ),
            const Spacer(),
            Container(
              width: 38,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFF2D27A),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    name.trim().isEmpty ? 'Mi tarjeta' : name.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '•••• ${digits.isEmpty ? '····' : digits}',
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
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final CardColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      selected: selected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [color.color, color.deep]),
            border: Border.all(
              color: selected ? colors.textPrimary : Colors.transparent,
              width: 3,
            ),
          ),
          child: selected
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
              : null,
        ),
      ),
    );
  }
}

class _DayField extends StatelessWidget {
  const _DayField({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int?>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('—')),
        for (var day = 1; day <= 31; day++)
          DropdownMenuItem<int?>(value: day, child: Text('$day')),
      ],
      onChanged: onChanged,
    );
  }
}
