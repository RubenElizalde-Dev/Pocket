import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import 'reminder_notifications.dart';
import 'reminder_repository.dart';
import 'reminder_style.dart';

class ReminderFormScreen extends StatefulWidget {
  const ReminderFormScreen({super.key, required this.repository, this.initial});

  final ReminderRepository repository;
  final Reminder? initial;

  @override
  State<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends State<ReminderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _notes = TextEditingController(text: widget.initial?.notes);
  late ReminderKind _kind = widget.initial?.kind ?? ReminderKind.birthday;
  late DateTime _date = widget.initial?.startsAt ?? _tomorrow();
  late TimeOfDay _time = widget.initial == null
      ? const TimeOfDay(hour: 9, minute: 0)
      : TimeOfDay.fromDateTime(widget.initial!.startsAt);
  late ReminderRepeat _repeat =
      widget.initial?.repeat ?? ReminderKind.birthday.defaultRepeat;
  late Set<int> _advance = widget.initial == null
      ? ReminderKind.birthday.defaultAdvance.toSet()
      : ReminderSchedule.advance(widget.initial!).toSet();
  late bool _knowsYear = widget.initial?.knowsYear ?? true;
  late bool _customized = widget.initial != null;
  bool _saving = false;

  static DateTime _tomorrow() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _setKind(ReminderKind kind) {
    setState(() {
      _kind = kind;
      if (!_customized) {
        _repeat = kind.defaultRepeat;
        _advance = kind.defaultAdvance.toSet();
      }
    });
  }

  DateTime get _startsAt {
    final year = _kind.countsYears && !_knowsYear
        ? DateTime.now().year
        : _date.year;
    return DateTime(year, _date.month, _date.day, _time.hour, _time.minute);
  }

  Reminder get _draft {
    final now = DateTime.now();
    return Reminder(
      id: '',
      title: _title.text,
      kind: _kind,
      startsAt: _startsAt,
      repeat: _repeat,
      advanceDays: ReminderSchedule.encodeAdvance(_advance),
      knowsYear: _knowsYear,
      enabled: true,
      notes: '',
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final past = _kind.countsYears;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(past ? 1900 : now.year - 1),
      lastDate: DateTime(now.year + 10, 12, 31),
      helpText: switch (_kind) {
        ReminderKind.birthday => 'Fecha de nacimiento',
        ReminderKind.anniversary => 'Fecha del aniversario',
        _ => 'Fecha',
      },
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      helpText: 'Hora del aviso',
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      final saved = await widget.repository.save(
        existing: widget.initial,
        title: _title.text.trim(),
        kind: _kind,
        startsAt: _startsAt,
        repeat: _repeat,
        advanceDays: _advance.toList(),
        knowsYear: _knowsYear,
        notes: _notes.text.trim(),
      );
      await ReminderNotifications.instance.requestPermission();
      if (mounted) Navigator.of(context).pop(saved);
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
    final draft = _draft;
    final alerts = ReminderSchedule.alerts([draft], limit: 1);
    final next = ReminderSchedule.next(draft);
    final years = next == null ? null : ReminderSchedule.yearsAt(draft, next);

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        text,
        style: textTheme.titleSmall?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    final dateText = _kind.countsYears && !_knowsYear
        ? formatDayMonth(_date)
        : formatDate(_date);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? 'Nuevo recordatorio' : 'Editar recordatorio',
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
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final kind in ReminderKind.values.where(
                          (k) => k.userCreated,
                        ))
                          ChoiceChip(
                            avatar: Icon(
                              kind.icon,
                              size: 18,
                              color: kind == _kind ? null : kind.color,
                            ),
                            label: Text(kind.label),
                            selected: kind == _kind,
                            onSelected: (_) => _setKind(kind),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _title,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Recordatorio',
                        hintText: _kind.hint,
                        prefixIcon: Icon(_kind.icon),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Escribe qué te recuerdo'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _PickerBox(
                            icon: Icons.event_rounded,
                            label: _kind == ReminderKind.birthday
                                ? 'Nació el'
                                : 'Fecha',
                            value: dateText,
                            onTap: _pickDate,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _PickerBox(
                            icon: Icons.schedule_rounded,
                            label: 'Hora',
                            value: formatTime(
                              DateTime(2000, 1, 1, _time.hour, _time.minute),
                            ),
                            onTap: _pickTime,
                          ),
                        ),
                      ],
                    ),
                    if (_kind.countsYears) ...[
                      const SizedBox(height: 4),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                        ),
                        value: _knowsYear,
                        onChanged: (v) => setState(() => _knowsYear = v),
                        title: Text(
                          _kind == ReminderKind.birthday
                              ? 'Sé el año en que nació'
                              : 'Sé el año en que empezó',
                        ),
                        subtitle: Text(
                          _knowsYear && years != null
                              ? (_kind == ReminderKind.birthday
                                    ? 'Cumplirá $years años'
                                    : 'Cumplirán $years años')
                              : 'Así te digo cuántos años cumple',
                        ),
                      ),
                    ],
                    label('Repetir'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final repeat in ReminderRepeat.values)
                          ChoiceChip(
                            label: Text(repeat.label),
                            selected: repeat == _repeat,
                            onSelected: (_) => setState(() {
                              _repeat = repeat;
                              _customized = true;
                            }),
                          ),
                      ],
                    ),
                    label('Avisarme'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final days in advanceOptions)
                          FilterChip(
                            label: Text(advanceLabel(days)),
                            selected: _advance.contains(days),
                            onSelected: (on) => setState(() {
                              _customized = true;
                              if (on) {
                                _advance.add(days);
                              } else if (_advance.length > 1) {
                                _advance.remove(days);
                              }
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.tile,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        spacing: 10,
                        children: [
                          Icon(
                            Icons.notifications_active_rounded,
                            color: colors.accent,
                          ),
                          Expanded(
                            child: Text(
                              alerts.isEmpty
                                  ? 'Esa fecha ya pasó: no habrá aviso.'
                                  : 'Próximo aviso: '
                                        '${formatWeekdayDate(alerts.first.fireAt)}, '
                                        '${formatTime(alerts.first.fireAt)}',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _notes,
                      minLines: 2,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Notas (opcional)',
                        hintText: 'Ideas de regalo, número de cuenta…',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'El celular programa el aviso sin internet. El aviso '
                      'dice qué es y cuándo; las notas se quedan cifradas '
                      'dentro de Pocket.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                        height: 1.35,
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
                        ? 'Guardar recordatorio'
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

class _PickerBox extends StatelessWidget {
  const _PickerBox({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 6,
                children: [
                  Icon(icon, size: 16, color: colors.textSecondary),
                  Text(
                    label,
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
