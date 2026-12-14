import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import 'trip_repository.dart';
import 'trip_style.dart';
import 'trip_widgets.dart';

class PlanFormScreen extends StatefulWidget {
  const PlanFormScreen({
    super.key,
    required this.repository,
    required this.trip,
    this.initial,
    this.day,
  });

  final TripRepository repository;
  final Trip trip;
  final TripPlan? initial;
  final DateTime? day;

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _place = TextEditingController(text: widget.initial?.place);
  late final _confirmation = TextEditingController(
    text: widget.initial?.confirmation,
  );
  late final _notes = TextEditingController(text: widget.initial?.notes);
  late PlanKind _kind = widget.initial?.kind ?? PlanKind.flight;
  late DateTime _date = dayOf(
    widget.initial?.startsAt ?? widget.day ?? widget.trip.startDate,
  );
  late TimeOfDay? _time = widget.initial == null || widget.initial!.allDay
      ? null
      : TimeOfDay.fromDateTime(widget.initial!.startsAt);
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _confirmation.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final trip = widget.trip;
    final first = trip.startDate.subtract(const Duration(days: 30));
    final last = trip.endDate.add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(first) || _date.isAfter(last)
          ? trip.startDate
          : _date,
      firstDate: first,
      lastDate: last,
      helpText: 'Día del plan',
    );
    if (picked != null) setState(() => _date = dayOf(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 12, minute: 0),
      helpText: 'Hora',
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final time = _time;
    try {
      final plan = await widget.repository.savePlan(
        existing: widget.initial,
        tripId: widget.trip.id,
        kind: _kind,
        title: _title.text.trim(),
        startsAt: DateTime(
          _date.year,
          _date.month,
          _date.day,
          time?.hour ?? 0,
          time?.minute ?? 0,
        ),
        allDay: time == null,
        place: _place.text.trim(),
        confirmation: _confirmation.text.trim(),
        notes: _notes.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(plan);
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
    final time = _time;
    final day =
        dayOf(_date).difference(dayOf(widget.trip.startDate)).inDays + 1;
    final length = TripStatus.of(widget.trip).length;
    final dayText = day >= 1 && day <= length
        ? 'Día $day · ${formatWeekdayDate(_date)}'
        : formatWeekdayDate(_date);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial == null ? 'Nuevo plan' : 'Editar plan'),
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
                    KindChips<PlanKind>(
                      values: PlanKind.values,
                      selected: _kind,
                      label: (k) => k.label,
                      icon: (k) => k.icon,
                      color: (k) => k.color,
                      onSelected: (k) => setState(() => _kind = k),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _title,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Qué es',
                        hintText: _kind.titleHint,
                        prefixIcon: Icon(_kind.icon),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Escribe qué es'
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
                            label: 'Día',
                            value: dayText,
                            onTap: _pickDate,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _PickerBox(
                            icon: Icons.schedule_rounded,
                            label: 'Hora',
                            value: time == null
                                ? 'Sin hora'
                                : formatTime(
                                    DateTime(
                                      2000,
                                      1,
                                      1,
                                      time.hour,
                                      time.minute,
                                    ),
                                  ),
                            onTap: _pickTime,
                            onClear: time == null
                                ? null
                                : () => setState(() => _time = null),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _place,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Lugar o dirección (opcional)',
                        hintText: 'Terminal 2, Av. Kukulcán km 12…',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _confirmation,
                      textCapitalization: TextCapitalization.characters,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Clave de reservación (opcional)',
                        hintText: 'ABC123',
                        prefixIcon: Icon(Icons.confirmation_number_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _notes,
                      minLines: 2,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Notas (opcional)',
                        hintText: 'Asiento, check-in, qué llevar…',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Todo se guarda cifrado solo en tu celular.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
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
                    widget.initial == null ? 'Guardar plan' : 'Guardar cambios',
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
    this.onClear,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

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
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          child: Row(
            children: [
              Expanded(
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
              if (onClear != null)
                IconButton(
                  tooltip: 'Quitar hora',
                  visualDensity: VisualDensity.compact,
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
