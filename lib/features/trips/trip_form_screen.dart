import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import 'trip_repository.dart';
import 'trip_style.dart';
import 'trip_widgets.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, required this.repository, this.initial});

  final TripRepository repository;
  final Trip? initial;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _notes = TextEditingController(text: widget.initial?.notes);
  late TripKind _kind = widget.initial?.kind ?? TripKind.beach;
  late DateTimeRange? _dates = widget.initial == null
      ? null
      : DateTimeRange(
          start: widget.initial!.startDate,
          end: widget.initial!.endDate,
        );
  bool _missingDates = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _dates,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5, 12, 31),
      helpText: '¿Cuándo es el viaje?',
      saveText: 'Listo',
    );
    if (picked == null) return;
    setState(() {
      _dates = picked;
      _missingDates = false;
    });
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState!.validate();
    final dates = _dates;
    if (dates == null) setState(() => _missingDates = true);
    if (!valid || dates == null || _saving) return;
    setState(() => _saving = true);
    try {
      final trip = await widget.repository.saveTrip(
        existing: widget.initial,
        name: _name.text.trim(),
        kind: _kind,
        startDate: dates.start,
        endDate: dates.end,
        notes: _notes.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(trip);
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
    final dates = _dates;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial == null ? 'Nuevo viaje' : 'Editar viaje'),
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
                      autofocus: widget.initial == null,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: '¿A dónde vas?',
                        hintText: 'Cancún, Oaxaca, Madrid…',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Escribe el destino'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Material(
                      color: colors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: _missingDates
                            ? BorderSide(color: Colors.red.shade400, width: 1.5)
                            : BorderSide.none,
                      ),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        leading: const Icon(Icons.date_range_rounded),
                        title: const Text('Fechas'),
                        subtitle: Text(
                          dates == null
                              ? 'Elige la ida y el regreso'
                              : '${formatDateRange(dates.start, dates.end)} · '
                                    '${TripStatus.of(_previewTrip(dates)).lengthText}',
                        ),
                        trailing: const Icon(Icons.edit_calendar_rounded),
                        onTap: _pickDates,
                      ),
                    ),
                    if (_missingDates)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                        child: Text(
                          'Elige las fechas del viaje',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.red.shade400,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Text(
                      'Tipo de viaje',
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sirve para sugerirte qué llevar en la maleta.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    KindChips<TripKind>(
                      values: TripKind.values,
                      selected: _kind,
                      label: (k) => k.label,
                      icon: (k) => k.icon,
                      color: (k) => k.color,
                      onSelected: (k) => setState(() => _kind = k),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _notes,
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Notas (opcional)',
                        hintText: 'Con quién vas, ideas, pendientes…',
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
                        ? 'Guardar viaje'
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

  Trip _previewTrip(DateTimeRange dates) {
    final now = DateTime.now();
    return Trip(
      id: '',
      name: '',
      kind: _kind,
      startDate: dates.start,
      endDate: dates.end,
      notes: '',
      createdAt: now,
      updatedAt: now,
    );
  }
}
