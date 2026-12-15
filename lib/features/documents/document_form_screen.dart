import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import '../reminders/reminder_notifications.dart';
import '../trips/trip_widgets.dart';
import 'document_photo_picker.dart';
import 'document_repository.dart';
import 'document_style.dart';

class DocumentFormScreen extends StatefulWidget {
  const DocumentFormScreen({
    super.key,
    required this.repository,
    this.initial,
    this.initialPhotos = const [],
  });

  final DocumentRepository repository;
  final PocketDocument? initial;
  final List<Uint8List> initialPhotos;

  @override
  State<DocumentFormScreen> createState() => _DocumentFormScreenState();
}

class _DocumentFormScreenState extends State<DocumentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late DocumentKind _kind = widget.initial?.kind ?? DocumentKind.ine;
  late final _title = TextEditingController(
    text: widget.initial?.title ?? _kind.label,
  );
  late final _holder = TextEditingController(text: widget.initial?.holder);
  late final _number = TextEditingController(text: widget.initial?.number);
  late final _notes = TextEditingController(text: widget.initial?.notes);
  late DateTime? _issuedAt = widget.initial?.issuedAt;
  late DateTime? _expiresAt = widget.initial?.expiresAt;
  late Set<int> _alerts = widget.initial == null
      ? defaultDocumentAdvance.toSet()
      : DocumentAlerts.parse(widget.initial!.alertDays).toSet();
  late final List<Uint8List> _photos = [...widget.initialPhotos];
  late bool _titleEdited =
      widget.initial != null &&
      widget.initial!.title != widget.initial!.kind.label;
  bool _saving = false;
  bool _picking = false;

  @override
  void dispose() {
    _title.dispose();
    _holder.dispose();
    _number.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _selectKind(DocumentKind kind) {
    setState(() {
      _kind = kind;
      if (!_titleEdited) _title.text = kind.label;
    });
  }

  Future<void> _pickDate({required bool expires}) async {
    final now = DateTime.now();
    final current = expires ? _expiresAt : _issuedAt;
    final picked = await showDatePicker(
      context: context,
      initialDate:
          current ??
          (expires ? DateTime(now.year + 1, now.month, now.day) : now),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 30, 12, 31),
      helpText: expires ? '¿Cuándo vence?' : '¿Cuándo te lo dieron?',
    );
    if (picked == null) return;
    setState(() {
      if (expires) {
        _expiresAt = picked;
        if (_alerts.isEmpty) _alerts = defaultDocumentAdvance.toSet();
      } else {
        _issuedAt = picked;
      }
    });
  }

  Future<void> _addPhoto() async {
    if (_picking || _photos.length >= maxDocumentPhotos) return;
    setState(() => _picking = true);
    try {
      final bytes = await pickDocumentPhoto(context);
      if (bytes != null && mounted) setState(() => _photos.add(bytes));
    } catch (_) {
      if (mounted) {
        _toast(
          'No se pudo abrir la cámara o la galería. Revisa los permisos de '
          'Pocket en los ajustes del celular.',
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      final document = await widget.repository.save(
        existing: widget.initial,
        kind: _kind,
        title: _title.text.trim(),
        holder: _holder.text.trim(),
        number: _number.text.trim(),
        issuedAt: _issuedAt,
        expiresAt: _expiresAt,
        alertDays: _expiresAt == null ? const [] : _alerts.toList(),
        notes: _notes.text.trim(),
        photos: _photos,
      );
      if (_expiresAt != null && _alerts.isNotEmpty) {
        await ReminderNotifications.instance.requestPermission();
      }
      if (mounted) Navigator.of(context).pop(document);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _toast('No se pudo guardar. Intenta de nuevo.');
    }
  }

  String _alertLabel(int days) => switch (days) {
    0 => 'El día que vence',
    7 => '1 semana antes',
    30 => '1 mes antes',
    60 => '2 meses antes',
    90 => '3 meses antes',
    _ => '$days días antes',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final expires = _expiresAt;

    Widget heading(String title, [String? hint]) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (hint != null)
            Text(
              hint,
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
        ],
      ),
    );

    Widget dateBox({
      required IconData icon,
      required String title,
      required DateTime? value,
      required String empty,
      required VoidCallback onTap,
      required VoidCallback onClear,
    }) => Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value == null ? empty : formatFullDate(value)),
        trailing: value == null
            ? const Icon(Icons.edit_calendar_rounded)
            : IconButton(
                tooltip: 'Quitar fecha',
                icon: const Icon(Icons.close_rounded),
                onPressed: onClear,
              ),
        onTap: onTap,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? 'Nuevo documento' : 'Editar documento',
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
                    KindChips<DocumentKind>(
                      values: DocumentKind.values,
                      selected: _kind,
                      label: (k) => k.label,
                      icon: (k) => k.icon,
                      color: (k) => k.color,
                      onSelected: _selectKind,
                    ),
                    heading(
                      'Fotos',
                      'Frente y reverso. Se guardan cifradas dentro de Pocket.',
                    ),
                    SizedBox(
                      height: 108,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (var i = 0; i < _photos.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: _PhotoSlot(
                                bytes: _photos[i],
                                label: switch (i) {
                                  0 => 'Frente',
                                  1 => 'Reverso',
                                  _ => 'Foto ${i + 1}',
                                },
                                onRemove: () =>
                                    setState(() => _photos.removeAt(i)),
                              ),
                            ),
                          if (_photos.length < maxDocumentPhotos)
                            _AddPhotoSlot(
                              busy: _picking,
                              label: _photos.isEmpty
                                  ? 'Agregar frente'
                                  : _photos.length == 1
                                  ? 'Agregar reverso'
                                  : 'Agregar foto',
                              onTap: _addPhoto,
                            ),
                        ],
                      ),
                    ),
                    heading('Datos'),
                    TextFormField(
                      controller: _title,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _titleEdited = true,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        hintText: 'INE de mamá, Pasaporte…',
                        prefixIcon: Icon(Icons.label_outline_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ponle un nombre'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _holder,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'A nombre de (opcional)',
                        hintText: 'Tú, tu pareja, tus hijos…',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _number,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      enableSuggestions: false,
                      textCapitalization: _kind.uppercaseNumber
                          ? TextCapitalization.characters
                          : TextCapitalization.none,
                      inputFormatters: [
                        if (_kind.uppercaseNumber) _UpperCaseFormatter(),
                      ],
                      decoration: InputDecoration(
                        labelText: '${_kind.numberLabel} (opcional)',
                        prefixIcon: const Icon(Icons.tag_rounded),
                      ),
                    ),
                    heading(
                      'Vigencia',
                      _kind.expires
                          ? 'Pocket te avisa antes de que venza.'
                          : 'Este documento normalmente no vence; deja la fecha '
                                'vacía si es tu caso.',
                    ),
                    dateBox(
                      icon: Icons.event_busy_rounded,
                      title: 'Vence',
                      value: expires,
                      empty: 'Sin fecha de vencimiento',
                      onTap: () => _pickDate(expires: true),
                      onClear: () => setState(() => _expiresAt = null),
                    ),
                    const SizedBox(height: 10),
                    dateBox(
                      icon: Icons.event_available_rounded,
                      title: 'Expedición (opcional)',
                      value: _issuedAt,
                      empty: 'Cuándo te lo dieron',
                      onTap: () => _pickDate(expires: false),
                      onClear: () => setState(() => _issuedAt = null),
                    ),
                    if (expires != null) ...[
                      heading(
                        'Avisarme',
                        'A las 9:00 a. m. Puedes elegir varios.',
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final days in documentAdvanceOptions.reversed)
                            FilterChip(
                              label: Text(_alertLabel(days)),
                              selected: _alerts.contains(days),
                              onSelected: (on) => setState(() {
                                _alerts = {..._alerts};
                                on ? _alerts.add(days) : _alerts.remove(days);
                              }),
                            ),
                        ],
                      ),
                      if (_alerts.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Sin avisos: Pocket no te recordará que vence.',
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.amber.shade800,
                            ),
                          ),
                        ),
                    ],
                    const SizedBox(height: 22),
                    TextFormField(
                      controller: _notes,
                      minLines: 2,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Notas (opcional)',
                        hintText:
                            'Dónde está el original, teléfono de la '
                            'aseguradora…',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Icon(
                          Icons.lock_rounded,
                          size: 16,
                          color: colors.textSecondary,
                        ),
                        Expanded(
                          child: Text(
                            'Las fotos y los datos se guardan cifrados solo en '
                            'este celular. El aviso solo dice el nombre y la '
                            'fecha, nunca el número.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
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
                        ? 'Guardar documento'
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

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}

class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot({
    required this.bytes,
    required this.label,
    required this.onRemove,
  });

  final Uint8List bytes;
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.memory(
              bytes,
              fit: BoxFit.cover,
              cacheWidth: 450,
              gaplessPlayback: true,
            ),
          ),
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton.filledTonal(
              tooltip: 'Quitar foto',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPhotoSlot extends StatelessWidget {
  const _AddPhotoSlot({
    required this.busy,
    required this.label,
    required this.onTap,
  });

  final bool busy;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: 150,
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: busy ? null : onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              busy
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Icon(
                      Icons.add_a_photo_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: colors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
