import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/secure_clipboard.dart';
import '../../core/utils/website_link.dart';
import 'password_entry.dart';

enum PasswordDetailAction { edit, delete }

Future<PasswordDetailAction?> showPasswordDetail(
  BuildContext context,
  PasswordEntry entry,
  Stream<List<PasswordChange>> history, {
  ValueChanged<bool>? onFavoriteChanged,
  VoidCallback? onCopied,
}) {
  return showModalBottomSheet<PasswordDetailAction>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colors.background,
    builder: (_) => _PasswordDetailSheet(
      entry: entry,
      history: history,
      onFavoriteChanged: onFavoriteChanged,
      onCopied: onCopied,
    ),
  );
}

Future<void> copySecret(
  BuildContext context,
  String label,
  String value,
) async {
  await SecureClipboard.copy(value);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          '$label copiado. Se borrará del portapapeles en '
          '${SecureClipboard.clearAfter.inSeconds} segundos.',
        ),
      ),
    );
}

class _PasswordDetailSheet extends StatefulWidget {
  const _PasswordDetailSheet({
    required this.entry,
    required this.history,
    this.onFavoriteChanged,
    this.onCopied,
  });

  final PasswordEntry entry;
  final Stream<List<PasswordChange>> history;
  final ValueChanged<bool>? onFavoriteChanged;
  final VoidCallback? onCopied;

  @override
  State<_PasswordDetailSheet> createState() => _PasswordDetailSheetState();
}

class _PasswordDetailSheetState extends State<_PasswordDetailSheet> {
  bool _showPassword = false;
  bool _showHistory = false;
  late bool _favorite = widget.entry.favorite;

  void _copy(String label, String value) {
    widget.onCopied?.call();
    copySecret(context, label, value);
  }

  Future<void> _openWebsite(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (opened || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el sitio web.')),
      );
  }

  void _toggleFavorite() {
    setState(() => _favorite = !_favorite);
    widget.onFavoriteChanged?.call(_favorite);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final entry = widget.entry;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                EntryAvatar(title: entry.title, icon: entry.icon),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        style: textTheme.titleLarge?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (entry.category case final category?)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            spacing: 4,
                            children: [
                              Icon(
                                category.icon,
                                size: 15,
                                color: colors.textSecondary,
                              ),
                              Text(
                                category.label,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (widget.onFavoriteChanged != null)
                  IconButton(
                    tooltip: _favorite
                        ? 'Quitar de favoritas'
                        : 'Agregar a favoritas',
                    onPressed: _toggleFavorite,
                    icon: Icon(
                      _favorite
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 30,
                      color: _favorite
                          ? Colors.amber.shade600
                          : colors.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (entry.username.isNotEmpty)
              _DetailField(
                label: 'Usuario o correo',
                value: entry.username,
                onCopy: () => _copy('Usuario', entry.username),
              ),
            _DetailField(
              label: 'Contraseña',
              value: _showPassword ? entry.password : '••••••••••••',
              spaced: _showPassword,
              extra: IconButton(
                tooltip: _showPassword ? 'Ocultar' : 'Mostrar',
                icon: Icon(
                  _showPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
              onCopy: () => _copy('Contraseña', entry.password),
            ),
            if (entry.website.isNotEmpty)
              _DetailField(
                label: 'Sitio web',
                value: entry.website,
                extra: switch (websiteUri(entry.website)) {
                  final uri? => IconButton(
                    tooltip: 'Abrir sitio web',
                    icon: Icon(Icons.open_in_new_rounded, color: colors.accent),
                    onPressed: () => _openWebsite(uri),
                  ),
                  null => null,
                },
                onCopy: () => _copy('Sitio web', entry.website),
              ),
            if (entry.notes.isNotEmpty)
              _DetailField(label: 'Notas', value: entry.notes),
            const SizedBox(height: 8),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      foregroundColor: Colors.red.shade400,
                      side: BorderSide(color: Colors.red.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Eliminar'),
                    onPressed: () =>
                        Navigator.of(context).pop(PasswordDetailAction.delete),
                  ),
                ),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text('Editar'),
                    onPressed: () =>
                        Navigator.of(context).pop(PasswordDetailAction.edit),
                  ),
                ),
              ],
            ),
            StreamBuilder<List<PasswordChange>>(
              stream: widget.history,
              builder: (context, snapshot) {
                final changes = snapshot.data ?? const <PasswordChange>[];
                if (changes.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    Material(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () =>
                            setState(() => _showHistory = !_showHistory),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.history_rounded,
                                size: 22,
                                color: colors.accentAlt,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Historial de cambios',
                                  style: textTheme.titleSmall?.copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.tileAlt,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${changes.length}',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colors.accentAlt,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              AnimatedRotation(
                                turns: _showHistory ? 0.5 : 0,
                                duration: const Duration(milliseconds: 200),
                                child: Icon(
                                  Icons.expand_more_rounded,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      alignment: Alignment.topCenter,
                      child: _showHistory
                          ? Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Column(
                                children: [
                                  for (final change in changes)
                                    _HistoryTile(
                                      key: ValueKey(change.id),
                                      change: change,
                                    ),
                                ],
                              ),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({
    required this.label,
    required this.value,
    this.onCopy,
    this.extra,
    this.spaced = false,
  });

  final String label;
  final String value;
  final VoidCallback? onCopy;
  final Widget? extra;
  final bool spaced;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: spaced ? 1.5 : null,
                  ),
                ),
              ],
            ),
          ),
          ?extra,
          if (onCopy != null)
            IconButton(
              tooltip: 'Copiar',
              icon: Icon(Icons.copy_rounded, color: colors.accent),
              onPressed: onCopy,
            ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatefulWidget {
  const _HistoryTile({super.key, required this.change});

  final PasswordChange change;

  @override
  State<_HistoryTile> createState() => _HistoryTileState();
}

class _HistoryTileState extends State<_HistoryTile> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final change = widget.change;
    final isPassword = change.field == PasswordField.password;
    final isEmpty = change.oldValue.isEmpty;
    final shown = isEmpty
        ? 'Sin usuario'
        : isPassword && !_visible
        ? '••••••••••••'
        : change.oldValue;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isPassword ? colors.tile : colors.tileAlt,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPassword ? Icons.key_rounded : Icons.person_outline_rounded,
              size: 20,
              color: isPassword ? colors.accent : colors.accentAlt,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPassword ? 'Contraseña anterior' : 'Usuario anterior',
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  shown,
                  style: textTheme.bodyLarge?.copyWith(
                    color: isEmpty ? colors.textSecondary : colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontStyle: isEmpty ? FontStyle.italic : null,
                    letterSpacing: isPassword && _visible ? 1.2 : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Cambiado el ${formatDateTime(change.changedAt)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isPassword)
            IconButton(
              tooltip: _visible ? 'Ocultar' : 'Mostrar',
              icon: Icon(
                _visible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () => setState(() => _visible = !_visible),
            ),
          if (!isEmpty)
            IconButton(
              tooltip: 'Copiar',
              icon: Icon(Icons.copy_rounded, color: colors.accent),
              onPressed: () => copySecret(
                context,
                isPassword ? 'Contraseña anterior' : 'Usuario anterior',
                change.oldValue,
              ),
            ),
        ],
      ),
    );
  }
}

class EntryAvatar extends StatelessWidget {
  const EntryAvatar({
    super.key,
    required this.title,
    this.icon,
    this.size = 46,
  });

  final String title;
  final Uint8List? icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(size * 0.3);
    final image = icon;
    if (image != null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: Colors.white, borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: Image.memory(
          image,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => _letter(colors),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: colors.tile, borderRadius: radius),
      child: _letter(colors),
    );
  }

  Widget _letter(PocketColors colors) {
    final letter = title.trim().isEmpty
        ? '?'
        : title.trim().characters.first.toUpperCase();
    return Center(
      child: Text(
        letter,
        style: TextStyle(
          color: colors.accent,
          fontSize: size * 0.43,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
