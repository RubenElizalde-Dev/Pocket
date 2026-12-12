import 'package:material_ui/material_ui.dart';

import '../../core/theme/pocket_colors.dart';

class PersonalPasswordsScreen extends StatelessWidget {
  const PersonalPasswordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Contraseñas personales')),
      body: Center(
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
                'Aquí podrás guardar las contraseñas de tus cuentas '
                'personales.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
