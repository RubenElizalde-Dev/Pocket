import 'package:material_ui/material_ui.dart';

import '../../core/theme/pocket_colors.dart';
import 'transfer_service.dart';

String transferSummary(TransferResult result) {
  if (result.isEmpty) {
    return 'Ya tenías todo: no había nada nuevo en el archivo.';
  }
  String count(int n, String one, String many) =>
      n == 1 ? '$n $one' : '$n $many';
  String passwords(int n) => count(n, 'contraseña', 'contraseñas');
  String expenses(int n) => count(n, 'gasto', 'gastos');
  final parts = [
    if (result.added > 0) 'Se agregaron ${passwords(result.added)}.',
    if (result.updated > 0) 'Se actualizaron ${passwords(result.updated)}.',
    if (result.cardsAdded > 0)
      'Se agregaron ${count(result.cardsAdded, 'tarjeta', 'tarjetas')}.',
    if (result.expensesAdded > 0)
      'Se agregaron ${expenses(result.expensesAdded)}.',
    if (result.expensesUpdated > 0)
      'Se actualizaron ${expenses(result.expensesUpdated)}.',
    if (result.tripsAdded > 0)
      'Se agregaron ${count(result.tripsAdded, 'viaje', 'viajes')}.',
    if (result.tripsUpdated > 0)
      'Se actualizaron ${count(result.tripsUpdated, 'viaje', 'viajes')}.',
    if (result.remindersAdded > 0)
      'Se agregaron '
          '${count(result.remindersAdded, 'recordatorio', 'recordatorios')}.',
    if (result.remindersUpdated > 0)
      'Se actualizaron '
          '${count(result.remindersUpdated, 'recordatorio', 'recordatorios')}.',
    if (result.documentsAdded > 0)
      'Se agregaron '
          '${count(result.documentsAdded, 'documento', 'documentos')}.',
    if (result.documentsUpdated > 0)
      'Se actualizaron '
          '${count(result.documentsUpdated, 'documento', 'documentos')}.',
  ];
  return parts.join(' ');
}

String transferErrorMessage(TransferError error) => switch (error) {
  TransferError.wrongPassword => 'Contraseña incorrecta o archivo dañado.',
  TransferError.notPocketFile => 'Este archivo no es de Pocket.',
  TransferError.newerVersion =>
    'El archivo viene de una versión más nueva de Pocket. Actualiza la app.',
};

class PocketFileActionCard extends StatelessWidget {
  const PocketFileActionCard({
    super.key,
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

class PocketFileStep extends StatelessWidget {
  const PocketFileStep({super.key, required this.number, required this.text});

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

class PocketFilePasswordDialog extends StatefulWidget {
  const PocketFilePasswordDialog({
    super.key,
    required this.creating,
    this.backup = false,
  });

  final bool creating;
  final bool backup;

  @override
  State<PocketFilePasswordDialog> createState() =>
      _PocketFilePasswordDialogState();
}

class _PocketFilePasswordDialogState extends State<PocketFilePasswordDialog> {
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
        !creating
            ? 'Contraseña del archivo'
            : widget.backup
            ? 'Contraseña del respaldo'
            : 'Contraseña de transferencia',
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                !creating
                    ? 'Escribe la contraseña que elegiste al crear el '
                          'archivo.'
                    : widget.backup
                    ? 'La necesitarás para recuperar tus datos. Guárdala en '
                          'un lugar seguro, fuera de este celular. Usa al '
                          'menos ${TransferService.minPasswordLength} '
                          'caracteres.'
                    : 'La necesitarás en el otro celular para abrir el '
                          'archivo. Usa al menos '
                          '${TransferService.minPasswordLength} caracteres.',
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
