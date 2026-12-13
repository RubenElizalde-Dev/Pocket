import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/database_scope.dart';
import '../../core/theme/pocket_colors.dart';
import 'transfer_service.dart';
import 'transfer_widgets.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  bool _busy = false;
  String _busyLabel = '';

  TransferService get _service => TransferService(DatabaseScope.of(context));

  Future<Directory> _workDir(String name) async =>
      Directory(p.join((await getTemporaryDirectory()).path, name));

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _send() async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const PocketFilePasswordDialog(creating: true),
    );
    if (password == null || !mounted) return;
    setState(() {
      _busy = true;
      _busyLabel = 'Creando archivo cifrado…';
    });
    try {
      final service = _service;
      final file = await service.export(
        await _workDir('transfer_out'),
        password,
      );
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/octet-stream')],
          subject: 'Transferencia de Pocket',
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (mounted) _toast('No se pudo crear el archivo. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _receive() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Elige el archivo de Pocket',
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
      _busyLabel = 'Descifrando y combinando tus datos…';
    });
    final service = _service;
    final dir = await _workDir('transfer_in');
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
      await dir.create(recursive: true);
      final local = File(p.join(dir.path, 'incoming.pocket'));
      await local.writeAsBytes(await picked.xFile.readAsBytes(), flush: true);
      final result = await service.import(local, password);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle_rounded, size: 40),
          title: const Text('¡Transferencia lista!'),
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
      if (mounted) _toast('No se pudo leer el archivo. Intenta de nuevo.');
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
      appBar: AppBar(title: const Text('Transferir a otro celular')),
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
                'Pasa tus datos a otro celular sin internet ni nube. Pocket '
                'crea un archivo cifrado con una contraseña que tú eliges.',
                style: textTheme.bodyLarge?.copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              PocketFileActionCard(
                icon: Icons.upload_rounded,
                title: 'Enviar desde este celular',
                body: 'Crea el archivo cifrado y compártelo.',
                onTap: _busy ? null : _send,
              ),
              const SizedBox(height: 12),
              PocketFileActionCard(
                icon: Icons.download_rounded,
                title: 'Recibir en este celular',
                body: 'Abre el archivo y escribe su contraseña.',
                useAltColor: true,
                onTap: _busy ? null : _receive,
              ),
              const SizedBox(height: 28),
              Text(
                '¿Cómo funciona?',
                style: textTheme.titleMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const PocketFileStep(
                number: 1,
                text:
                    'En este celular toca "Enviar" y elige una contraseña '
                    'de transferencia.',
              ),
              const PocketFileStep(
                number: 2,
                text:
                    'Manda el archivo al otro celular por Quick Share, '
                    'AirDrop, cable USB o como prefieras.',
              ),
              const PocketFileStep(
                number: 3,
                text:
                    'En el otro celular abre Pocket, toca "Transferir a otro '
                    'celular" y luego "Recibir".',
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
                    Icon(Icons.info_outline_rounded, color: colors.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Lo que recibas se combina con lo que ya tienes, sin '
                        'duplicar nada. Si olvidas la contraseña del archivo, '
                        'nadie podrá abrirlo, ni siquiera tú.',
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
