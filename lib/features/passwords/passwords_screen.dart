import 'package:material_ui/material_ui.dart';

import '../../core/database/database_scope.dart';
import '../../core/storage/app_preferences.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import 'online_icons.dart';
import 'password_category.dart';
import 'password_detail_sheet.dart';
import 'password_entry.dart';
import 'password_form_screen.dart';
import 'password_health.dart';
import 'password_health_screen.dart';
import 'password_repository.dart';
import 'password_vault.dart';
import 'trash_screen.dart';

class PasswordsScreen extends StatefulWidget {
  const PasswordsScreen({super.key, this.vault = PasswordVault.personal});

  final PasswordVault vault;

  @override
  State<PasswordsScreen> createState() => _PasswordsScreenState();
}

class _PasswordsScreenState extends State<PasswordsScreen> {
  final _search = TextEditingController();
  PasswordRepository? _repository;
  Stream<List<PasswordEntry>>? _stream;
  Stream<PasswordHealthReport>? _health;
  Stream<Set<PasswordCategory>>? _categories;
  Stream<bool>? _hasFavorites;
  Stream<int>? _trashCount;
  PasswordFilter _filter = const PasswordFilter.all();
  PasswordSort _sort = PasswordSort.name;

  PasswordRepository get _repo => _repository!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_repository == null) {
      _repository = PasswordRepository(
        DatabaseScope.of(context),
        vault: widget.vault,
      );
      final saved = PreferencesScope.of(context).passwordSort;
      _sort = PasswordSort.values.firstWhere(
        (s) => s.name == saved,
        orElse: () => PasswordSort.name,
      );
      _stream = _query();
      _health = _repo.watchHealth();
      _categories = _repo.watchUsedCategories();
      _hasFavorites = _repo.watchHasFavorites();
      _trashCount = _repo.watchTrashCount();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _toggleOnlineIcons(bool enabled) async {
    if (enabled) {
      await PreferencesScope.of(context).setOnlineIcons(false);
      if (mounted) _toast('Búsqueda de íconos desactivada');
    } else {
      await askToEnableOnlineIcons(context);
    }
  }

  void _openHealth() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PasswordHealthScreen(repository: _repo),
      ),
    );
  }

  Stream<List<PasswordEntry>> _query() =>
      _repo.watch(query: _search.text, filter: _filter, sort: _sort);

  void _watch() {
    setState(() => _stream = _query());
  }

  void _setFilter(PasswordFilter filter) {
    _filter = filter;
    _watch();
  }

  void _setSort(PasswordSort sort) {
    _sort = sort;
    PreferencesScope.of(context).setPasswordSort(sort.name);
    _watch();
  }

  void _copyPassword(PasswordEntry entry) {
    _repo.recordCopy(entry.id);
    copySecret(context, 'Contraseña', entry.password);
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
    try {
      await _repo.moveToTrash(entry.id);
    } catch (_) {
      if (mounted) _toast('No se pudo eliminar. Intenta de nuevo.');
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '"${entry.title}" se movió a la papelera. '
            'Puedes recuperarla durante ${PasswordRepository.trashDays} días.',
          ),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => _repo.restore(entry.id),
          ),
        ),
      );
  }

  void _openTrash() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TrashScreen(repository: _repo)),
    );
  }

  Future<void> _open(PasswordEntry entry) async {
    final action = await showPasswordDetail(
      context,
      entry,
      _repo.watchHistory(entry.id),
      onFavoriteChanged: (favorite) => _repo.setFavorite(entry.id, favorite),
      onCopied: () => _repo.recordCopy(entry.id),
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
        final hasAny =
            searching || !_filter.isAll || (entries?.isNotEmpty ?? false);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Contraseñas'),
                Text(
                  widget.vault.shortTitle,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: context.colors.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            actions: [
              if (hasAny)
                IconButton(
                  tooltip: 'Revisión de seguridad',
                  icon: const Icon(Icons.health_and_safety_outlined),
                  onPressed: _openHealth,
                ),
              if (hasAny)
                PopupMenuButton<PasswordSort>(
                  tooltip: 'Ordenar',
                  icon: const Icon(Icons.swap_vert_rounded),
                  onSelected: _setSort,
                  itemBuilder: (_) => [
                    for (final sort in PasswordSort.values)
                      CheckedPopupMenuItem<PasswordSort>(
                        value: sort,
                        checked: sort == _sort,
                        child: Text(sort.label),
                      ),
                  ],
                ),
              StreamBuilder<int>(
                stream: _trashCount,
                builder: (context, trash) => ValueListenableBuilder<bool>(
                  valueListenable: PreferencesScope.of(context).onlineIcons,
                  builder: (context, enabled, _) => PopupMenuButton<_MenuItem>(
                    tooltip: 'Más opciones',
                    onSelected: (item) => switch (item) {
                      _MenuItem.icons => _toggleOnlineIcons(enabled),
                      _MenuItem.trash => _openTrash(),
                    },
                    itemBuilder: (_) => [
                      CheckedPopupMenuItem<_MenuItem>(
                        value: _MenuItem.icons,
                        checked: enabled,
                        child: const Text('Buscar íconos en internet'),
                      ),
                      PopupMenuItem<_MenuItem>(
                        value: _MenuItem.trash,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.delete_outline_rounded),
                          title: Text(
                            (trash.data ?? 0) > 0
                                ? 'Papelera (${trash.data})'
                                : 'Papelera',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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
              ? _EmptyState(vault: widget.vault, onAdd: _add)
              : Column(
                  children: [
                    StreamBuilder<PasswordHealthReport>(
                      stream: _health,
                      builder: (context, health) {
                        final report = health.data;
                        if (report == null || report.allGood) {
                          return const SizedBox.shrink();
                        }
                        return _HealthBanner(
                          atRisk: report.atRisk,
                          onTap: _openHealth,
                        );
                      },
                    ),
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
                    StreamBuilder<Set<PasswordCategory>>(
                      stream: _categories,
                      builder: (context, categories) => StreamBuilder<bool>(
                        stream: _hasFavorites,
                        builder: (context, favorites) => _FilterBar(
                          selected: _filter,
                          hasFavorites: favorites.data ?? false,
                          categories: {...?categories.data, ?_filter.category},
                          onSelected: _setFilter,
                        ),
                      ),
                    ),
                    Expanded(
                      child: entries.isEmpty
                          ? _NoResults(
                              query: _search.text.trim(),
                              filter: _filter,
                            )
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
                                sort: _sort,
                                onTap: () => _open(entries[index]),
                                onCopy: () => _copyPassword(entries[index]),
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

class _HealthBanner extends StatelessWidget {
  const _HealthBanner({required this.atRisk, required this.onTap});

  final int atRisk;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
      child: Material(
        color: colors.tile,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: colors.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        atRisk == 1
                            ? '1 contraseña necesita atención'
                            : '$atRisk contraseñas necesitan atención',
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Toca para ver la revisión de seguridad.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: colors.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query, required this.filter});

  final String query;
  final PasswordFilter filter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
      child: Column(
        children: [
          Icon(
            query.isEmpty && filter.favoritesOnly
                ? Icons.star_border_rounded
                : Icons.search_off_rounded,
            size: 44,
            color: colors.accent,
          ),
          const SizedBox(height: 12),
          Text(
            query.isNotEmpty
                ? 'No encontramos nada para "$query"'
                : filter.favoritesOnly
                ? 'Aún no tienes favoritas. Abre una cuenta y toca la estrella.'
                : 'No hay contraseñas en esta categoría.',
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
  const _PasswordTile({
    required this.entry,
    required this.sort,
    required this.onTap,
    required this.onCopy,
  });

  final PasswordEntry entry;
  final PasswordSort sort;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  String? get _usage {
    final used = entry.lastUsedAt;
    return switch (sort) {
      PasswordSort.name => null,
      PasswordSort.mostCopied => [
        switch (entry.copyCount) {
          0 => 'Sin copias',
          1 => '1 copia',
          final n => '$n copias',
        },
        if (used != null) formatRelative(used),
      ].join(' · '),
      PasswordSort.recentlyUsed =>
        used == null ? 'Sin usar todavía' : 'Usada ${formatRelative(used)}',
      PasswordSort.recentlyAdded =>
        'Agregada ${formatRelative(entry.createdAt)}',
      PasswordSort.recentlyUpdated =>
        'Modificada ${formatRelative(entry.updatedAt)}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final subtitle = entry.username.isNotEmpty ? entry.username : entry.website;
    final usage = _usage;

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
              Stack(
                clipBehavior: Clip.none,
                children: [
                  EntryAvatar(title: entry.title, icon: entry.icon),
                  if (entry.favorite)
                    Positioned(
                      right: -5,
                      bottom: -5,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.star_rounded,
                          size: 17,
                          color: Colors.amber.shade600,
                        ),
                      ),
                    ),
                ],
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
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    if (usage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          usage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copiar contraseña',
                icon: Icon(Icons.copy_rounded, color: colors.accent),
                onPressed: onCopy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.vault, required this.onAdd});

  final PasswordVault vault;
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
              child: Icon(vault.icon, size: 42, color: colors.accent),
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
              vault.emptyText,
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

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.hasFavorites,
    required this.categories,
    required this.onSelected,
  });

  final PasswordFilter selected;
  final bool hasFavorites;
  final Set<PasswordCategory> categories;
  final ValueChanged<PasswordFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ordered = [
      for (final c in PasswordCategory.values)
        if (categories.contains(c)) c,
    ];
    if (!hasFavorites && ordered.isEmpty && selected.isAll) {
      return const SizedBox.shrink();
    }

    Widget chip(PasswordFilter filter, String label, IconData? icon) {
      final isSelected = selected == filter;
      return ChoiceChip(
        avatar: icon == null
            ? null
            : Icon(
                icon,
                size: 18,
                color: isSelected
                    ? colors.onButton
                    : filter.favoritesOnly
                    ? Colors.amber.shade600
                    : colors.textSecondary,
              ),
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        onSelected: (_) =>
            onSelected(isSelected ? const PasswordFilter.all() : filter),
      );
    }

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
        children: [
          for (final widget in [
            chip(const PasswordFilter.all(), 'Todas', null),
            if (hasFavorites || selected.favoritesOnly)
              chip(
                const PasswordFilter.favorites(),
                'Favoritas',
                Icons.star_rounded,
              ),
            for (final c in ordered)
              chip(PasswordFilter.category(c), c.label, c.icon),
          ]) ...[widget, const SizedBox(width: 8)],
        ],
      ),
    );
  }
}

enum _MenuItem { icons, trash }
