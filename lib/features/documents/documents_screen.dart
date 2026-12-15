import 'package:material_ui/material_ui.dart';

import '../../core/database/database_scope.dart';
import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/widgets/empty_message.dart';
import 'document_detail_screen.dart';
import 'document_form_screen.dart';
import 'document_repository.dart';
import 'document_widgets.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  DocumentRepository? _repository;
  Stream<List<DocumentSummary>>? _documents;

  DocumentRepository get _repo => _repository!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_repository == null) {
      _repository = DocumentRepository(DatabaseScope.of(context));
      _documents = _repo.watchAll();
    }
  }

  Future<void> _add() async {
    final document = await Navigator.of(context).push<PocketDocument>(
      MaterialPageRoute(builder: (_) => DocumentFormScreen(repository: _repo)),
    );
    if (document == null || !mounted) return;
    _open(document);
  }

  void _open(PocketDocument document) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            DocumentDetailScreen(repository: _repo, documentId: document.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return StreamBuilder<List<DocumentSummary>>(
      stream: _documents,
      builder: (context, snapshot) {
        final documents = snapshot.data;
        final hasAny = documents != null && documents.isNotEmpty;

        Widget section(String title) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 10),
          child: Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        );

        Widget tile(DocumentSummary summary) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: DocumentTile(
            summary: summary,
            onTap: () => _open(summary.document),
          ),
        );

        Widget body() {
          if (snapshot.hasError) {
            return const Center(
              child: EmptyMessage(
                icon: Icons.error_outline_rounded,
                title: 'No se pudieron cargar tus documentos',
                body: 'Cierra y vuelve a abrir esta pantalla.',
              ),
            );
          }
          if (documents == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!hasAny) {
            return Center(
              child: SingleChildScrollView(
                child: EmptyMessage(
                  icon: Icons.badge_rounded,
                  title: 'Tus documentos, siempre a la mano',
                  body:
                      'Guarda tu INE, pasaporte, licencia, CURP o póliza con '
                      'fotos cifradas. Pocket te avisa antes de que venzan.',
                  action: 'Agregar documento',
                  onAction: _add,
                ),
              ),
            );
          }
          final attention =
              [
                for (final s in documents)
                  if (_needsAttention(s.document)) s,
              ]..sort(
                (a, b) =>
                    DocumentExpiry.of(a.document).days
                        .compareTo(DocumentExpiry.of(b.document).days),
              );
          final rest = [
            for (final s in documents)
              if (!_needsAttention(s.document)) s,
          ];

          return ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              96 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              _StatusCard(documents: documents),
              if (attention.isNotEmpty) ...[
                section('Atención'),
                for (final s in attention) tile(s),
              ],
              if (rest.isNotEmpty) ...[
                section(attention.isEmpty ? 'Tus documentos' : 'Al día'),
                for (final s in rest) tile(s),
              ],
            ],
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Documentos')),
          floatingActionButton: hasAny
              ? FloatingActionButton.extended(
                  onPressed: _add,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Documento'),
                )
              : null,
          body: body(),
        );
      },
    );
  }

  static bool _needsAttention(PocketDocument document) {
    final state = DocumentExpiry.of(document).state;
    return state == ExpiryState.expired || state == ExpiryState.soon;
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.documents});

  final List<DocumentSummary> documents;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final expiries = [for (final s in documents) DocumentExpiry.of(s.document)];
    final expired = expiries
        .where((e) => e.state == ExpiryState.expired)
        .length;
    final soon = expiries.where((e) => e.state == ExpiryState.soon).length;

    final (Color color, IconData icon, String title, String body) = expired > 0
        ? (
            Colors.red.shade400,
            Icons.error_rounded,
            expired == 1
                ? '1 documento vencido'
                : '$expired documentos vencidos',
            soon > 0
                ? 'Y $soon por vencer en los próximos 3 meses.'
                : 'Renuévalo y actualiza su fecha en Pocket.',
          )
        : soon > 0
        ? (
            Colors.amber.shade700,
            Icons.schedule_rounded,
            soon == 1
                ? '1 documento por vencer'
                : '$soon documentos por vencer',
            'En los próximos 3 meses. Agenda el trámite con tiempo.',
          )
        : (
            Colors.green.shade600,
            Icons.verified_rounded,
            'Todo al día',
            documents.length == 1
                ? '1 documento guardado y cifrado.'
                : '${documents.length} documentos guardados y cifrados.',
          );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        spacing: 14,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  body,
                  style: textTheme.bodyMedium?.copyWith(
                    color: context.colors.textPrimary,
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
