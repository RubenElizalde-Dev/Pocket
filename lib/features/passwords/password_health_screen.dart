import 'package:material_ui/material_ui.dart';

import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import 'password_detail_sheet.dart';
import 'password_entry.dart';
import 'password_form_screen.dart';
import 'password_health.dart';
import 'password_repository.dart';

class PasswordHealthScreen extends StatefulWidget {
  const PasswordHealthScreen({super.key, required this.repository});

  final PasswordRepository repository;

  @override
  State<PasswordHealthScreen> createState() => _PasswordHealthScreenState();
}

class _PasswordHealthScreenState extends State<PasswordHealthScreen> {
  late final Stream<PasswordHealthReport> _stream = widget.repository
      .watchHealth();

  Future<void> _edit(PasswordEntry original) async {
    final entry = await Navigator.of(context).push<PasswordEntry>(
      MaterialPageRoute(builder: (_) => PasswordFormScreen(initial: original)),
    );
    if (entry == null) return;
    try {
      await widget.repository.save(entry);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Cambios guardados')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar. Intenta de nuevo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Revisión de seguridad')),
      body: StreamBuilder<PasswordHealthReport>(
        stream: _stream,
        builder: (context, snapshot) {
          final report = snapshot.data;
          if (report == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              _Summary(report: report),
              if (report.weak.isNotEmpty)
                _Section(
                  icon: Icons.warning_amber_rounded,
                  title: 'Débiles',
                  count: report.weak.length,
                  body:
                      'Son fáciles de adivinar. Cámbialas por una generada '
                      'con el botón de generar contraseña.',
                  children: [
                    for (final e in report.weak)
                      _IssueTile(
                        entry: e,
                        detail: e.username.isNotEmpty ? e.username : null,
                        onTap: () => _edit(e),
                      ),
                  ],
                ),
              if (report.reused.isNotEmpty)
                _Section(
                  icon: Icons.copy_all_rounded,
                  title: 'Repetidas',
                  count: report.reused.fold(0, (sum, g) => sum + g.length),
                  body:
                      'Si una se filtra, todas las cuentas que la usan quedan '
                      'expuestas. Usa una distinta en cada cuenta.',
                  children: [
                    for (final group in report.reused) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                        child: Text(
                          'La misma contraseña en ${group.length} cuentas',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: context.colors.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      for (final e in group)
                        _IssueTile(
                          entry: e,
                          detail: e.username.isNotEmpty ? e.username : null,
                          onTap: () => _edit(e),
                        ),
                      const SizedBox(height: 6),
                    ],
                  ],
                ),
              if (report.old.isNotEmpty)
                _Section(
                  icon: Icons.schedule_rounded,
                  title: 'Sin cambiar en más de un año',
                  count: report.old.length,
                  body: 'Cambiarlas de vez en cuando reduce el riesgo.',
                  children: [
                    for (final a in report.old)
                      _IssueTile(
                        entry: a.entry,
                        detail: 'Último cambio: ${formatDate(a.since)}',
                        onTap: () => _edit(a.entry),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: context.colors.textSecondary,
                  ),
                  Flexible(
                    child: Text(
                      'La revisión se hace solo en tu celular.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.report});

  final PasswordHealthReport report;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final total = report.total;
    final ratio = total == 0 ? 1.0 : report.healthy / total;
    final color = report.allGood
        ? Colors.green.shade500
        : ratio >= 0.6
        ? colors.button
        : Colors.red.shade400;
    final title = total == 0
        ? 'Aún no hay contraseñas'
        : report.allGood
        ? '¡Todo en orden!'
        : report.atRisk == 1
        ? '1 contraseña necesita atención'
        : '${report.atRisk} contraseñas necesitan atención';
    final body = total == 0
        ? 'Cuando guardes contraseñas, aquí verás qué tan seguras son.'
        : report.allGood
        ? 'Tus contraseñas son fuertes, únicas y recientes.'
        : 'Toca cada una para cambiarla.';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: ratio,
                  strokeWidth: 9,
                  strokeCap: StrokeCap.round,
                  backgroundColor: colors.tile,
                  color: color,
                ),
                Center(
                  child: total == 0 || report.allGood
                      ? Icon(Icons.check_rounded, size: 40, color: color)
                      : Text(
                          '${report.healthy}/$total',
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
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
                const SizedBox(height: 4),
                Text(
                  body,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                    height: 1.35,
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

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.count,
    required this.body,
    required this.children,
  });

  final IconData icon;
  final String title;
  final int count;
  final String body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: colors.accent, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colors.tile,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 4, 0, 12),
            child: Text(
              body,
              style: textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                height: 1.35,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _IssueTile extends StatelessWidget {
  const _IssueTile({required this.entry, required this.onTap, this.detail});

  final PasswordEntry entry;
  final String? detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
            child: Row(
              children: [
                EntryAvatar(title: entry.title, icon: entry.icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (detail != null)
                        Text(
                          detail!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  'Cambiar',
                  style: textTheme.labelLarge?.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w800,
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
