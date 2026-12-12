import 'package:material_ui/material_ui.dart';

import '../theme/pocket_colors.dart';
import '../widgets/pocket_logo.dart';
import 'app_lock_controller.dart';

class AppLockScope extends InheritedWidget {
  const AppLockScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final AppLockController controller;

  static AppLockController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppLockScope>()?.controller;

  @override
  bool updateShouldNotify(AppLockScope oldWidget) =>
      controller != oldWidget.controller;
}

class AppLockGate extends StatelessWidget {
  const AppLockGate({super.key, required this.controller, required this.child});

  final AppLockController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => controller.registerActivity(),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final locked = controller.locked;
          final covered = !locked && controller.obscured;
          return Stack(
            children: [
              ExcludeSemantics(
                excluding: locked || covered,
                child: AbsorbPointer(absorbing: locked, child: child),
              ),
              if (locked)
                Positioned.fill(child: LockScreen(controller: controller))
              else if (covered)
                const Positioned.fill(child: _PrivacyCover()),
            ],
          );
        },
      ),
    );
  }
}

class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.controller});

  final AppLockController controller;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = WidgetsBinding.instance.lifecycleState;
      if (mounted && (state == null || state == AppLifecycleState.resumed)) {
        widget.controller.unlock();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final controller = widget.controller;

    return Material(
      color: colors.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 132,
                  height: 132,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.tile,
                    shape: BoxShape.circle,
                  ),
                  child: const PocketLogo(size: 92),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Icon(Icons.lock_rounded, color: colors.accent, size: 26),
                    Flexible(
                      child: Text(
                        'Pocket está bloqueado',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Usa tu huella, tu rostro o el bloqueo de tu celular '
                  'para entrar.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: controller.authenticating
                      ? null
                      : controller.unlock,
                  icon: const Icon(Icons.fingerprint_rounded, size: 26),
                  label: const Text('Desbloquear'),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: controller.failed
                      ? Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            'No se pudo verificar. Intenta de nuevo.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: Colors.red.shade400,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.background,
      child: const Center(child: PocketLogo(size: 96)),
    );
  }
}
