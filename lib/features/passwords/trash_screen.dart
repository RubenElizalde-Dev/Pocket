import 'package:material_ui/material_ui.dart';

import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import 'password_detail_sheet.dart';
import 'password_entry.dart';
import 'password_repository.dart';

class TrashScreen extends StatefulWidget {
  const TrashScreen({super.key, required this.repository});

  final PasswordRepository repository;

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  late final Stream<List<PasswordEntry>> _trash;

  PasswordRepository get _repo => widget.repository;

  @override
  void initState() {
    super.initState();
    _trash = _repo.watchTrash();
    _repo.purgeExpired();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _restore(PasswordEntry entry) async {
    try {
      await _repo.restore(entry.id);
      if (mounted) _toast('"${entry.title}" se restauró');
    } catch (_) {
      if (mounted) _toast('No se pudo restaurar. Intenta de nuevo.');
    }
  }

  Future<void> _deleteForever(PasswordEntry entry) async {
    final ok = await _confirm(
      title: '¿Eliminar "${entry.title}" para siempre?',
      message: 'Se borrará junto con su historial y no se podrá recuperar.',
      action: 'Eliminar',
    );
    if (!ok) return;
    try {
      await _repo.deleteForever(entry.id);
      if (mounted) _toast('Eliminada para siempre');
    } catch (_) {
      if (mounted) _toast('No se pudo eliminar. Intenta de nuevo.');
    }
  }

  Future<void> _empty(int count) async {
    final ok = await _confirm(
      title: '¿Vaciar la papelera?',
      message: count == 1
          ? 'Se borrará 1 contraseña para siempre y no se podrá recuperar.'
          : 'Se borrarán $count contraseñas para siempre y no se podrán '
                'recuperar.',
      action: 'Vaciar',
    );
    if (!ok) return;
    try {
      await _repo.emptyTrash();
      if (mounted) _toast('Papelera vacía');
    } catch (_) {
      if (mounted) _toast('No se pudo vaciar. Intenta de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PasswordEntry>>(
      stream: _trash,
      builder: (context, snapshot) {
        final entries = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Papelera'),
            actions: [
              if (entries != null && entries.isNotEmpty)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red.shade400,
                  ),
                  onPressed: () => _empty(entries.length),
                  child: const Text('Vaciar'),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: entries == null
              ? const Center(child: CircularProgressIndicator())
              : entries.isEmpty
              ? const _EmptyTrash()
              : ListView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    4,
                    20,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    const _TrashNote(),
                    const SizedBox(height: 14),
                    for (final entry in entries) ...[
                      _TrashTile(
                        entry: entry,
                        onRestore: () => _restore(entry),
                        onDelete: () => _deleteForever(entry),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

String _remaining(DateTime deletedAt) {
  final purge = PasswordRepository.purgeDate(deletedAt);
  final hours = purge.difference(DateTime.now()).inHours;
  if (hours < 24) return 'Se borra hoy';
  final days = (hours / 24).ceil();
  return days == 1 ? 'Se borra en 1 día' : 'Se borra en $days días';
}

class _TrashNote extends StatelessWidget {
  const _TrashNote();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: colors.tile,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule_rounded, color: colors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Lo que eliminas se guarda aquí, cifrado, durante '
              '${PasswordRepository.trashDays} días. Después se borra para '
              'siempre.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textPrimary, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrashTile extends StatelessWidget {
  const _TrashTile({
    required this.entry,
    required this.onRestore,
    required this.onDelete,
  });

  final PasswordEntry entry;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final deletedAt = entry.deletedAt ?? DateTime.now();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Opacity(
                opacity: 0.6,
                child: EntryAvatar(title: entry.title, icon: entry.icon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Eliminada ${formatRelative(deletedAt)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    Text(
                      _remaining(deletedAt),
                      style: textTheme.labelSmall?.copyWith(
                        color: Colors.red.shade400,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    foregroundColor: Colors.red.shade400,
                    side: BorderSide(color: Colors.red.shade200),
                    textStyle: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_forever_rounded, size: 20),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Eliminar'),
                  ),
                ),
              ),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    backgroundColor: colors.tile,
                    foregroundColor: colors.accent,
                    textStyle: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onRestore,
                  icon: const Icon(Icons.restore_rounded, size: 20),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Restaurar'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyTrash extends StatelessWidget {
  const _EmptyTrash();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: colors.tile,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                size: 42,
                color: colors.accent,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'La papelera está vacía',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Si eliminas una contraseña, podrás recuperarla aquí durante '
              '${PasswordRepository.trashDays} días.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
