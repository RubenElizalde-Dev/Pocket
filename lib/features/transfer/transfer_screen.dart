import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/database_scope.dart';
import '../../core/theme/pocket_colors.dart';
import 'transfer_service.dart';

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
      builder: (_) => const _TransferPasswordDialog(creating: true),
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
      builder: (_) => const _TransferPasswordDialog(creating: false),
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
          content: Text(_summary(result)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    } on TransferException catch (e) {
      if (mounted) _toast(_message(e.error));
    } catch (_) {
      if (mounted) _toast('No se pudo leer el archivo. Intenta de nuevo.');
    } finally {
      if (await dir.exists()) await dir.delete(recursive: true);
      if (mounted) setState(() => _busy = false);
    }
  }

  String _summary(TransferResult result) {
    if (result.added == 0 && result.updated == 0) {
      return 'Ya tenías todo: no había nada nuevo en el archivo.';
    }
    String plural(int n) => n == 1 ? '$n contraseña' : '$n contraseñas';
    final parts = [
      if (result.added > 0) 'Se agregaron ${plural(result.added)}.',
      if (result.updated > 0) 'Se actualizaron ${plural(result.updated)}.',
    ];
    return parts.join(' ');
  }

  String _message(TransferError error) => switch (error) {
    TransferError.wrongPassword => 'Contraseña incorrecta o archivo dañado.',
    TransferError.notPocketFile => 'Este archivo no es de Pocket.',
    TransferError.newerVersion =>
      'El archivo viene de una versión más nueva de Pocket. Actualiza la app.',
  };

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
              _ActionCard(
                icon: Icons.upload_rounded,
                title: 'Enviar desde este celular',
                body: 'Crea el archivo cifrado y compártelo.',
                onTap: _busy ? null : _send,
              ),
              const SizedBox(height: 12),
              _ActionCard(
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
              const _Step(
                number: 1,
                text:
                    'En este celular toca "Enviar" y elige una contraseña '
                    'de transferencia.',
              ),
              const _Step(
                number: 2,
                text:
                    'Manda el archivo al otro celular por Quick Share, '
                    'AirDrop, cable USB o como prefieras.',
              ),
              const _Step(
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

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.useAltColor = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onTap;
  final bool useAltColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: useAltColor ? colors.accentAlt : colors.button,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.tileAlt,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: textTheme.labelLarge?.copyWith(
                color: colors.accentAlt,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                text,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textPrimary,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransferPasswordDialog extends StatefulWidget {
  const _TransferPasswordDialog({required this.creating});

  final bool creating;

  @override
  State<_TransferPasswordDialog> createState() =>
      _TransferPasswordDialogState();
}

class _TransferPasswordDialogState extends State<_TransferPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final creating = widget.creating;
    final toggle = IconButton(
      tooltip: _obscure ? 'Mostrar' : 'Ocultar',
      icon: Icon(
        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      ),
      onPressed: () => setState(() => _obscure = !_obscure),
    );

    return AlertDialog(
      title: Text(
        creating ? 'Contraseña de transferencia' : 'Contraseña del archivo',
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                creating
                    ? 'La necesitarás en el otro celular para abrir el '
                          'archivo. Usa al menos '
                          '${TransferService.minPasswordLength} caracteres.'
                    : 'Escribe la contraseña que elegiste al enviar.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  suffixIcon: toggle,
                ),
                validator: (v) {
                  final value = v ?? '';
                  if (value.isEmpty) return 'Escribe la contraseña';
                  if (creating &&
                      value.length < TransferService.minPasswordLength) {
                    return 'Mínimo ${TransferService.minPasswordLength} caracteres';
                  }
                  return null;
                },
                onFieldSubmitted: creating ? null : (_) => _submit(),
              ),
              if (creating) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirm,
                  obscureText: _obscure,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: const InputDecoration(
                    labelText: 'Repite la contraseña',
                  ),
                  validator: (v) => v != _password.text
                      ? 'Las contraseñas no coinciden'
                      : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(creating ? 'Crear archivo' : 'Abrir'),
        ),
      ],
    );
  }
}
