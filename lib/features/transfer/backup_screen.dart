import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/database/database_scope.dart';
import '../../core/storage/app_preferences.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import 'transfer_service.dart';
import 'transfer_widgets.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  static const reminderOptions = [
    (days: 7, label: 'Cada semana'),
    (days: 14, label: 'Cada 2 semanas'),
    (days: 30, label: 'Cada mes'),
    (days: 0, label: 'Nunca'),
  ];

  static bool isOverdue(DateTime? lastBackup, int days, [DateTime? now]) =>
      lastBackup == null ||
      (days > 0 &&
          (now ?? DateTime.now()).difference(lastBackup).inDays >= days);

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _busy = false;
  String _busyLabel = '';

  late final AppPreferences _preferences = PreferencesScope.of(context);

  TransferService get _service => TransferService(DatabaseScope.of(context));

  Future<Directory> _workDir(String name) async =>
      Directory(p.join((await getTemporaryDirectory()).path, name));

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _create() async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) =>
          const PocketFilePasswordDialog(creating: true, backup: true),
    );
    if (password == null || !mounted) return;
    setState(() {
      _busy = true;
      _busyLabel = 'Creando respaldo cifrado…';
    });
    final service = _service;
    final dir = await _workDir('backup_out');
    try {
      final file = await service.export(dir, password, backup: true);
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _busyLabel = 'Elige dónde guardarlo…');
      final saved = await FilePicker.saveFile(
        fileName: p.basename(file.path),
        bytes: bytes,
        dialogTitle: 'Guardar respaldo de Pocket',
      );
      if (saved == null) {
        if (mounted) _toast('No se guardó el respaldo.');
        return;
      }
      await _preferences.setLastBackupAt(DateTime.now());
      if (!mounted) return;
      setState(() {});
      _toast('Respaldo guardado. Cópialo a tu computadora o a una USB.');
    } catch (_) {
      if (mounted) _toast('No se pudo crear el respaldo. Intenta de nuevo.');
    } finally {
      if (await dir.exists()) await dir.delete(recursive: true);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Elige el respaldo de Pocket',
    );
    if (picked == null || !mounted) return;
    if (!picked.name.toLowerCase().endsWith(TransferService.extension)) {
      _toast('Elige un archivo de Pocket (termina en .pocket).');
      return;
    }
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const PocketFilePasswordDialog(creating: false),
    );
    if (password == null || !mounted) return;
    setState(() {
      _busy = true;
      _busyLabel = 'Descifrando y recuperando tus datos…';
    });
    final service = _service;
    final dir = await _workDir('backup_in');
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
      final local = File(p.join(dir.path, 'backup.pocket'));
      await local.writeAsBytes(await picked.xFile.readAsBytes(), flush: true);
      final result = await service.import(local, password);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle_rounded, size: 40),
          title: const Text('¡Respaldo recuperado!'),
          content: Text(transferSummary(result)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    } on TransferException catch (e) {
      if (mounted) _toast(transferErrorMessage(e.error));
    } catch (_) {
      if (mounted) _toast('No se pudo leer el respaldo. Intenta de nuevo.');
    } finally {
      if (await dir.exists()) await dir.delete(recursive: true);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Respaldo cifrado')),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Text(
                'Guarda una copia cifrada de tus datos en un archivo, para '
                'recuperarlos si pierdes o cambias el celular. Sin nube ni '
                'cuentas: el archivo es tuyo.',
                style: textTheme.bodyLarge?.copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              _LastBackupCard(
                lastBackup: _preferences.lastBackupAt,
                days: _preferences.backupReminderDays,
              ),
              const SizedBox(height: 16),
              Text(
                'Recordarme hacer respaldo',
                style: textTheme.titleSmall?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in BackupScreen.reminderOptions)
                    ChoiceChip(
                      label: Text(option.label),
                      selected: _preferences.backupReminderDays == option.days,
                      showCheckmark: false,
                      onSelected: (_) async {
                        await _preferences.setBackupReminderDays(option.days);
                        if (mounted) setState(() {});
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              PocketFileActionCard(
                icon: Icons.save_alt_rounded,
                title: 'Crear respaldo',
                body: 'Elige una contraseña y dónde guardar el archivo.',
                onTap: _busy ? null : _create,
              ),
              const SizedBox(height: 12),
              PocketFileActionCard(
                icon: Icons.settings_backup_restore_rounded,
                title: 'Recuperar un respaldo',
                body: 'Abre el archivo y escribe su contraseña.',
                useAltColor: true,
                onTap: _busy ? null : _restore,
              ),
              const SizedBox(height: 28),
              Text(
                'Consejos',
                style: textTheme.titleMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const PocketFileStep(
                number: 1,
                text:
                    'Guarda el archivo fuera del celular: pásalo a tu '
                    'computadora por cable o cópialo a una USB.',
              ),
              const PocketFileStep(
                number: 2,
                text:
                    'Haz un respaldo nuevo cada mes o después de guardar '
                    'contraseñas importantes.',
              ),
              const PocketFileStep(
                number: 3,
                text:
                    'Anota la contraseña del respaldo en un lugar seguro. '
                    'Sin ella nadie puede abrirlo, ni siquiera tú.',
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.tile,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline_rounded, color: colors.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'El archivo va cifrado con tu contraseña. Pocket no '
                        'lo sube a ningún lado: tú eliges dónde se guarda. '
                        'Al recuperarlo se combina con lo que ya tienes, sin '
                        'duplicar nada. La papelera no se incluye.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_busy)
            Positioned.fill(
              child: ColoredBox(
                color: colors.background.withValues(alpha: 0.85),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        _busyLabel,
                        style: textTheme.bodyLarge?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LastBackupCard extends StatelessWidget {
  const _LastBackupCard({required this.lastBackup, required this.days});

  final DateTime? lastBackup;
  final int days;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final last = lastBackup;
    final overdue = BackupScreen.isOverdue(last, days);
    final tint = overdue ? Colors.amber.shade700 : Colors.green.shade600;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tint.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(
            overdue ? Icons.warning_amber_rounded : Icons.verified_rounded,
            color: tint,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  last == null
                      ? 'Aún no tienes respaldos'
                      : 'Último respaldo: ${formatRelative(last)}',
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  last == null
                      ? 'Si pierdes el celular, perderías tus contraseñas.'
                      : overdue
                      ? 'Ya toca hacer otro para no perder lo nuevo.'
                      : days > 0
                      ? 'Vas bien. Te recordaremos cuando toque otro.'
                      : 'Vas bien. Los recordatorios están apagados.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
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
