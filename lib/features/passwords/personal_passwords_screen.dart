import 'package:material_ui/material_ui.dart';

import '../../core/database/database_scope.dart';
import '../../core/theme/pocket_colors.dart';
import 'password_detail_sheet.dart';
import 'password_entry.dart';
import 'password_form_screen.dart';
import 'password_repository.dart';

class PersonalPasswordsScreen extends StatefulWidget {
  const PersonalPasswordsScreen({super.key});

  @override
  State<PersonalPasswordsScreen> createState() =>
      _PersonalPasswordsScreenState();
}

class _PersonalPasswordsScreenState extends State<PersonalPasswordsScreen> {
  final _search = TextEditingController();
  PasswordRepository? _repository;
  Stream<List<PasswordEntry>>? _stream;

  PasswordRepository get _repo => _repository!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_repository == null) {
      _repository = PasswordRepository(DatabaseScope.of(context));
      _stream = _repo.watch();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _watch() {
    setState(() => _stream = _repo.watch(query: _search.text));
  }

  void _clearSearch() {
    _search.clear();
    _watch();
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    try {
      await action();
      if (mounted) _toast(done);
    } catch (_) {
      if (mounted) _toast('No se pudo guardar. Intenta de nuevo.');
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _add() async {
    final entry = await Navigator.of(context).push<PasswordEntry>(
      MaterialPageRoute(builder: (_) => const PasswordFormScreen()),
    );
    if (entry == null) return;
    await _run(() => _repo.save(entry), 'Contraseña guardada');
  }

  Future<void> _edit(PasswordEntry original) async {
    final entry = await Navigator.of(context).push<PasswordEntry>(
      MaterialPageRoute(builder: (_) => PasswordFormScreen(initial: original)),
    );
    if (entry == null) return;
    await _run(() => _repo.save(entry), 'Cambios guardados');
  }

  Future<void> _delete(PasswordEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar "${entry.title}"?'),
        content: const Text(
          'Se borrará de este celular y no se puede recuperar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(() => _repo.delete(entry.id), 'Contraseña eliminada');
  }

  Future<void> _open(PasswordEntry entry) async {
    final action = await showPasswordDetail(
      context,
      entry,
      _repo.watchHistory(entry.id),
    );
    switch (action) {
      case PasswordDetailAction.edit:
        await _edit(entry);
      case PasswordDetailAction.delete:
        await _delete(entry);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PasswordEntry>>(
      stream: _stream,
      builder: (context, snapshot) {
        final entries = snapshot.data;
        final searching = _search.text.trim().isNotEmpty;
        final hasAny = searching || (entries?.isNotEmpty ?? false);

        return Scaffold(
          appBar: AppBar(title: const Text('Contraseñas personales')),
          floatingActionButton: hasAny
              ? FloatingActionButton.extended(
                  onPressed: _add,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Agregar'),
                )
              : null,
          body: snapshot.hasError
              ? _ErrorState(onRetry: _watch)
              : entries == null
              ? const Center(child: CircularProgressIndicator())
              : !hasAny
              ? _EmptyState(onAdd: _add)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      child: TextField(
                        controller: _search,
                        onChanged: (_) => _watch(),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Buscar por nombre, usuario o sitio',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: searching
                              ? IconButton(
                                  tooltip: 'Limpiar búsqueda',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: _clearSearch,
                                )
                              : null,
                        ),
                      ),
                    ),
                    Expanded(
                      child: entries.isEmpty
                          ? _NoResults(query: _search.text.trim())
                          : ListView.separated(
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: EdgeInsets.fromLTRB(
                                20,
                                8,
                                20,
                                100 + MediaQuery.paddingOf(context).bottom,
                              ),
                              itemCount: entries.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) => _PasswordTile(
                                entry: entries[index],
                                onTap: () => _open(entries[index]),
                              ),
                            ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 44, color: colors.accent),
          const SizedBox(height: 12),
          Text(
            'No encontramos nada para "$query"',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordTile extends StatelessWidget {
  const _PasswordTile({required this.entry, required this.onTap});

  final PasswordEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final subtitle = entry.username.isNotEmpty ? entry.username : entry.website;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              EntryAvatar(title: entry.title),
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
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copiar contraseña',
                icon: Icon(Icons.copy_rounded, color: colors.accent),
                onPressed: () =>
                    copySecret(context, 'Contraseña', entry.password),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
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
              child: Icon(Icons.key_rounded, size: 42, color: colors.accent),
            ),
            const SizedBox(height: 24),
            Text(
              'Aún no tienes contraseñas',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Guarda aquí las contraseñas de tus cuentas personales. '
              'Se quedan cifradas solo en tu celular.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Agregar contraseña'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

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
            Icon(Icons.lock_outline_rounded, size: 48, color: colors.accent),
            const SizedBox(height: 16),
            Text(
              'No se pudieron leer tus contraseñas',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tus datos siguen guardados y cifrados. Intenta de nuevo.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}
