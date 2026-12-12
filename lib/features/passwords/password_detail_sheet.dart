import 'package:material_ui/material_ui.dart';

import '../../core/theme/pocket_colors.dart';
import '../../core/utils/secure_clipboard.dart';
import 'password_entry.dart';

enum PasswordDetailAction { edit, delete }

Future<PasswordDetailAction?> showPasswordDetail(
  BuildContext context,
  PasswordEntry entry,
) {
  return showModalBottomSheet<PasswordDetailAction>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colors.background,
    builder: (_) => _PasswordDetailSheet(entry: entry),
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
  const _PasswordDetailSheet({required this.entry});

  final PasswordEntry entry;

  @override
  State<_PasswordDetailSheet> createState() => _PasswordDetailSheetState();
}

class _PasswordDetailSheetState extends State<_PasswordDetailSheet> {
  bool _showPassword = false;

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
                EntryAvatar(title: entry.title),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    entry.title,
                    style: textTheme.titleLarge?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (entry.username.isNotEmpty)
              _DetailField(
                label: 'Usuario o correo',
                value: entry.username,
                onCopy: () => copySecret(context, 'Usuario', entry.username),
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
              onCopy: () => copySecret(context, 'Contraseña', entry.password),
            ),
            if (entry.website.isNotEmpty)
              _DetailField(
                label: 'Sitio web',
                value: entry.website,
                onCopy: () => copySecret(context, 'Sitio web', entry.website),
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

class EntryAvatar extends StatelessWidget {
  const EntryAvatar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final letter = title.trim().isEmpty
        ? '?'
        : title.trim().characters.first.toUpperCase();

    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.tile,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        letter,
        style: TextStyle(
          color: colors.accent,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
