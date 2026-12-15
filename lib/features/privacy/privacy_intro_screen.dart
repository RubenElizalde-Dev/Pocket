import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/security/app_lock.dart';
import '../../core/storage/app_preferences.dart';
import '../../core/theme/pocket_colors.dart';
import '../home/home_screen.dart';

class PrivacyIntroScreen extends StatelessWidget {
  const PrivacyIntroScreen({super.key, required this.preferences});

  final AppPreferences preferences;

  Future<void> _accept(BuildContext context) async {
    await preferences.markPrivacyIntroSeen();
    if (!context.mounted) return;
    AppLockScope.maybeOf(context)?.arm();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = context.colors;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: colors.systemOverlay,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: const _PrivacyContent(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.button,
                      foregroundColor: colors.onButton,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onPressed: () => _accept(context),
                    child: const Text('¡Entendido!'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacyContent extends StatelessWidget {
  const _PrivacyContent();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = context.colors;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.accent.withValues(alpha: 0.12),
              border: Border.all(
                color: colors.accent.withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: Icon(Icons.shield_outlined, size: 48, color: colors.accent),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Tus datos se quedan contigo',
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Pocket funciona 100% sin conexión. Todo lo que guardes aquí va '
          'cifrado y nunca sale de tu celular.',
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: colors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 36),
        const _PrivacyPoint(
          icon: Icons.smartphone_outlined,
          title: 'Todo vive en tu celular',
          body:
              'Tus contraseñas, gastos, viajes, recordatorios y documentos '
              'se guardan solo en este dispositivo.',
        ),
        const _PrivacyPoint(
          icon: Icons.lock_outline_rounded,
          title: 'Todo va cifrado',
          useAltColor: true,
          body:
              'Tus datos se guardan cifrados con AES-256. Aunque alguien '
              'copie los archivos, no podrá leerlos.',
        ),
        const _PrivacyPoint(
          icon: Icons.fingerprint_rounded,
          title: 'Protegido con tu huella',
          body:
              'Por seguridad, al tocar "¡Entendido!" y cada vez que abras '
              'Pocket te pediremos tu huella, tu rostro o el bloqueo de tu '
              'celular.',
        ),
        const _PrivacyPoint(
          icon: Icons.cloud_off_outlined,
          title: 'Sin servidores ni nube',
          useAltColor: true,
          body:
              'No hay cuentas ni sincronización, y Pocket no envía tus datos. '
              'Solo si activas los íconos, consulta el nombre del sitio para '
              'traer su logo.',
        ),
        const _PrivacyPoint(
          icon: Icons.wifi_off_outlined,
          title: 'Compruébalo tú mismo',
          body:
              'Apaga el Wi-Fi y los datos móviles: Pocket seguirá funcionando '
              'exactamente igual.',
        ),
      ],
    );
  }
}

class _PrivacyPoint extends StatelessWidget {
  const _PrivacyPoint({
    required this.icon,
    required this.title,
    required this.body,
    this.useAltColor = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool useAltColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: useAltColor ? colors.tileAlt : colors.tile,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: useAltColor ? colors.accentAlt : colors.accent,
              size: 22,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                    height: 1.4,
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
