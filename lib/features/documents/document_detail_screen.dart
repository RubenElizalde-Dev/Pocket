import 'package:material_ui/material_ui.dart';

import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import '../passwords/password_detail_sheet.dart';
import '../reminders/reminder_repository.dart';
import 'document_form_screen.dart';
import 'document_repository.dart';
import 'document_widgets.dart';

class DocumentDetailScreen extends StatefulWidget {
  const DocumentDetailScreen({
    super.key,
    required this.repository,
    required this.documentId,
  });

  final DocumentRepository repository;
  final String documentId;

  @override
  State<DocumentDetailScreen> createState() => _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends State<DocumentDetailScreen> {
  late final _details = widget.repository.watch(widget.documentId);
  bool _showNumber = false;

  Future<void> _edit(DocumentDetails details) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentFormScreen(
          repository: widget.repository,
          initial: details.document,
          initialPhotos: [for (final p in details.photos) p.image],
        ),
      ),
    );
  }

  Future<void> _delete(DocumentDetails details) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: Text('¿Borrar ${details.document.title}?'),
        content: const Text(
          'Se borran sus fotos, sus datos y sus avisos. No se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await widget.repository.delete(details.document.id);
    if (mounted) Navigator.of(context).pop();
  }

  void _openPhoto(DocumentDetails details, int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PhotoViewer(
          photos: [for (final p in details.photos) p.image],
          initial: index,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentDetails?>(
      stream: _details,
      builder: (context, snapshot) {
        final details = snapshot.data;
        if (details == null) {
          return Scaffold(
            appBar: AppBar(),
            body: snapshot.connectionState == ConnectionState.waiting
                ? const Center(child: CircularProgressIndicator())
                : const Center(child: Text('Este documento ya no existe.')),
          );
        }
        return _buildDetails(context, details);
      },
    );
  }

  Widget _buildDetails(BuildContext context, DocumentDetails details) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final document = details.document;
    final kind = document.kind;
    final expiry = DocumentExpiry.of(document);
    final reminder = details.reminder;
    final alerts = reminder == null
        ? const <int>[]
        : ReminderSchedule.advance(reminder);

    Widget row({
      required IconData icon,
      required String label,
      required String value,
      Widget? trailing,
    }) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(icon, color: colors.textSecondary),
      title: Text(
        label,
        style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
      ),
      subtitle: Text(
        value,
        style: textTheme.bodyLarge?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      trailing: trailing,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(document.title),
        actions: [
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => _edit(details),
          ),
          PopupMenuButton<void>(
            tooltip: 'Más opciones',
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: () => _delete(details),
                child: const ListTile(
                  leading: Icon(Icons.delete_outline_rounded),
                  title: Text('Borrar documento'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (details.photos.isEmpty)
            Material(
              color: kind.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => _edit(details),
                child: SizedBox(
                  height: 160,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8,
                    children: [
                      Icon(kind.icon, size: 48, color: kind.color),
                      Text(
                        'Agrega una foto del documento',
                        style: textTheme.labelLarge?.copyWith(
                          color: kind.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 210,
              child: PageView.builder(
                controller: PageController(viewportFraction: 0.92),
                padEnds: false,
                itemCount: details.photos.length,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () => _openPhoto(details, i),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Image.memory(
                        details.photos[i].image,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              Icon(kind.icon, color: kind.color),
              Expanded(
                child: Text(
                  kind.label,
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ExpiryChip(expiry: expiry),
            ],
          ),
          const SizedBox(height: 14),
          Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                if (document.holder.isNotEmpty)
                  row(
                    icon: Icons.person_outline_rounded,
                    label: 'A nombre de',
                    value: document.holder,
                  ),
                if (document.number.isNotEmpty)
                  row(
                    icon: Icons.tag_rounded,
                    label: kind.numberLabel,
                    value: _showNumber
                        ? document.number
                        : maskNumber(document.number),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: _showNumber ? 'Ocultar' : 'Mostrar',
                          icon: Icon(
                            _showNumber
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                          ),
                          onPressed: () =>
                              setState(() => _showNumber = !_showNumber),
                        ),
                        IconButton(
                          tooltip: 'Copiar',
                          icon: const Icon(Icons.copy_rounded),
                          onPressed: () => copySecret(
                            context,
                            kind.numberLabel,
                            document.number,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (document.expiresAt != null)
                  row(
                    icon: Icons.event_busy_rounded,
                    label: 'Vence',
                    value: formatFullDate(document.expiresAt!),
                  ),
                if (document.issuedAt != null)
                  row(
                    icon: Icons.event_available_rounded,
                    label: 'Expedición',
                    value: formatFullDate(document.issuedAt!),
                  ),
                if (document.expiresAt != null)
                  row(
                    icon: alerts.isEmpty
                        ? Icons.notifications_off_outlined
                        : Icons.notifications_active_outlined,
                    label: 'Avisos',
                    value: alerts.isEmpty ? 'Sin avisos' : _alertsText(alerts),
                  ),
                if (document.holder.isEmpty &&
                    document.number.isEmpty &&
                    document.expiresAt == null &&
                    document.issuedAt == null)
                  row(
                    icon: Icons.info_outline_rounded,
                    label: 'Sin datos',
                    value: 'Toca editar para agregar el número o la vigencia',
                  ),
              ],
            ),
          ),
          if (expiry.state == ExpiryState.expired ||
              expiry.state == ExpiryState.soon) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.tips_and_updates_rounded,
                    color: Colors.amber.shade800,
                  ),
                  Expanded(
                    child: Text(
                      expiry.state == ExpiryState.expired
                          ? 'Este documento ya venció. Cuando lo renueves, '
                                'actualiza la fecha y las fotos.'
                          : 'Las citas para renovar pueden tardar semanas. '
                                'Conviene agendar el trámite pronto.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (document.notes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Material(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      'Notas',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    SelectableText(
                      document.notes,
                      style: textTheme.bodyLarge?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _alertsText(List<int> days) {
    String one(int d) => switch (d) {
      0 => 'el día',
      7 => '1 semana antes',
      30 => '1 mes antes',
      60 => '2 meses antes',
      90 => '3 meses antes',
      _ => '$d días antes',
    };
    final sorted = [...days]..sort((a, b) => b.compareTo(a));
    final text = sorted.map(one).join(', ');
    return '${text[0].toUpperCase()}${text.substring(1)} · 9:00 a. m.';
  }
}
