import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/theme/theme_mode_button.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/pocket_logo.dart';
import '../../core/database/database_scope.dart';
import '../../core/storage/app_preferences.dart';
import '../documents/documents_screen.dart';
import '../expenses/expenses_screen.dart';
import '../passwords/password_vault.dart';
import '../reminders/reminders_screen.dart';
import '../search/search_screen.dart';
import '../transfer/backup_screen.dart';
import '../passwords/passwords_screen.dart';
import '../transfer/transfer_screen.dart';
import '../trips/trips_screen.dart';
import 'feature_card_look.dart';
import 'home_feature.dart';
import 'home_messages.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static final features = [
    for (final vault in PasswordVault.values)
      HomeFeature(
        icon: vault.icon,
        title: vault.title,
        description: vault.description,
        builder: (_) => PasswordsScreen(vault: vault),
      ),
    HomeFeature(
      icon: Icons.credit_card_rounded,
      title: 'Gastos por tarjeta',
      description: 'Lo que llevas gastado este mes en cada tarjeta.',
      builder: (_) => const ExpensesScreen(),
    ),
    HomeFeature(
      icon: Icons.flight_takeoff_rounded,
      title: 'Próximos viajes',
      description: 'Cuenta regresiva, itinerario y lista de maleta.',
      builder: (_) => const TripsScreen(),
    ),
    HomeFeature(
      icon: Icons.notifications_active_rounded,
      title: 'Recordatorios',
      description: 'Cumpleaños, pagos y pendientes con aviso a tiempo.',
      builder: (_) => const RemindersScreen(),
    ),
    HomeFeature(
      icon: Icons.badge_rounded,
      title: 'Documentos',
      description: 'INE, pasaporte y más, con aviso antes de que venzan.',
      builder: (_) => const DocumentsScreen(),
    ),
  ];

  static String greetingFor(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 12) return '¡Buenos días!';
    if (hour >= 12 && hour < 19) return '¡Buenas tardes!';
    return '¡Buenas noches!';
  }

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _message = HomeMessages.pick();
  Stream<int>? _saved;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _saved ??= DatabaseScope.of(context).watchSavedCount();
  }

  Future<void> _snoozeBackup() async {
    await PreferencesScope.of(context)
        .snoozeBackupReminder(const Duration(days: 7));
    if (mounted) setState(() {});
  }

  Future<void> _open(WidgetBuilder builder) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: builder));
    if (!mounted) return;
    setState(() => _message = HomeMessages.pick());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [PocketLogo(size: 30), Text('Pocket')],
        ),
        actions: const [ThemeModeButton()],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            sliver: SliverToBoxAdapter(child: _HomeHero(message: _message)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverToBoxAdapter(
              child: _SearchBar(
                onTap: () => _open((_) => const SearchScreen()),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: StreamBuilder<int>(
              stream: _saved,
              builder: (context, saved) {
                final preferences = PreferencesScope.of(context);
                if ((saved.data ?? 0) == 0 ||
                    !preferences.backupReminderDue()) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: _BackupReminder(
                    lastBackup: preferences.lastBackupAt,
                    onBackup: () => _open((_) => const BackupScreen()),
                    onLater: _snoozeBackup,
                  ),
                );
              },
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Tus herramientas',
                style: textTheme.titleLarge?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverToBoxAdapter(
              child: _FeatureGrid(onOpen: (feature) => _open(feature.builder)),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  0,
                  20,
                  20 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4,
                  children: [
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: colors.textSecondary,
                        textStyle: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: () => _open((_) => const BackupScreen()),
                      icon: const Icon(Icons.save_alt_rounded, size: 20),
                      label: const Text('Respaldo'),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: colors.textSecondary,
                        textStyle: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: () => _open((_) => const TransferScreen()),
                      icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                      label: const Text('Transferir a otro celular'),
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

class _HomeHero extends StatelessWidget {
  const _HomeHero({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.hero,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -44,
            child: _Circle(
              size: 150,
              color: isDark
                  ? AppColors.orange
                  : AppColors.sun.withValues(alpha: 0.6),
            ),
          ),
          Positioned(
            right: 64,
            bottom: -56,
            child: _Circle(size: 104, color: AppColors.sky),
          ),
          Positioned(
            left: -24,
            bottom: -34,
            child: _Circle(
              size: 76,
              color: isDark
                  ? AppColors.sun
                  : Colors.white.withValues(alpha: 0.18),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 18, 22),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        HomeScreen.greetingFor(DateTime.now()),
                        style: textTheme.headlineSmall?.copyWith(
                          color: colors.onHero,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        message,
                        style: textTheme.bodyLarge?.copyWith(
                          color: colors.onHero.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const _Pill(
                        icon: Icons.wifi_off_rounded,
                        label: '100% local y cifrado',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 104,
                  height: 104,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.cream,
                    shape: BoxShape.circle,
                  ),
                  child: const PocketLogo(size: 78),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackupReminder extends StatelessWidget {
  const _BackupReminder({
    required this.lastBackup,
    required this.onBackup,
    required this.onLater,
  });

  final DateTime? lastBackup;
  final VoidCallback onBackup;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final tint = Colors.amber.shade700;
    final last = lastBackup;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tint.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.save_alt_rounded, color: tint),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Es buen momento para un respaldo',
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      last == null
                          ? 'Aún no tienes ninguno. Si pierdes el celular, '
                                'perderías tus datos.'
                          : 'El último fue ${formatRelative(last)}. Guarda '
                                'uno nuevo en tu computadora o una USB.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: colors.textSecondary,
                ),
                onPressed: onLater,
                child: const Text('Después'),
              ),
              TextButton(onPressed: onBackup, child: const Text('Respaldar')),
            ],
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label:
          'Buscar en todo Pocket. Encuentra contraseñas, gastos, viajes, '
          'recordatorios y documentos.',
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
              child: Row(
                spacing: 14,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.button.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.search_rounded, color: colors.accent),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          '¿Qué estás buscando?',
                          style: textTheme.titleSmall?.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Busca en todas tus herramientas a la vez, '
                          'por ejemplo «Netflix».',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(icon, size: 16, color: AppColors.orangeDeep),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid({required this.onOpen});

  final ValueChanged<HomeFeature> onOpen;

  static const _spacing = 14.0;
  static const _minCardWidth = 150.0;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final minWidth = _minCardWidth * textScale;
        final columns =
            ((constraints.maxWidth + _spacing) / (minWidth + _spacing))
                .floor()
                .clamp(1, 4);
        final features = HomeScreen.features;
        final rows = <List<HomeFeature>>[
          for (var i = 0; i < features.length; i += columns)
            features.sublist(i, (i + columns).clamp(0, features.length)),
        ];

        return Column(
          children: [
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: _spacing),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: _spacing,
                    children: [
                      for (var i = 0; i < columns; i++)
                        Expanded(
                          child: i < row.length
                              ? _FeatureCard(
                                  feature: row[i],
                                  look: FeatureCardLook.forIndex(
                                    features.indexOf(row[i]),
                                  ),
                                  onTap: () => onOpen(row[i]),
                                )
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.feature,
    required this.look,
    required this.onTap,
  });

  final HomeFeature feature;
  final FeatureCardLook look;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final filled = look.filled;
    final titleColor = filled ? look.onFilled : colors.textPrimary;
    final bodyColor = filled
        ? look.onFilled.withValues(alpha: 0.82)
        : colors.textSecondary;
    final iconBox = filled ? look.onFilled : look.color;
    final iconColor = filled ? look.deep : Colors.white;
    final arrowBox = filled
        ? look.onFilled.withValues(alpha: 0.22)
        : look.soft(brightness);
    final arrowColor = filled
        ? look.onFilled
        : (brightness == Brightness.dark ? look.color : look.deep);
    final circleIcon =
        look.decor == CardDecor.diamonds || look.decor == CardDecor.dots;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: filled ? null : colors.surface,
          gradient: filled
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [look.color, look.deep],
                )
              : null,
          borderRadius: BorderRadius.circular(24),
        ),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned.fill(
                child: CardDecoration(look: look, icon: feature.icon),
              ),
              Container(
                constraints: const BoxConstraints(minHeight: 176),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: iconBox,
                        shape: circleIcon
                            ? BoxShape.circle
                            : BoxShape.rectangle,
                        borderRadius: circleIcon
                            ? null
                            : BorderRadius.circular(18),
                      ),
                      child: Icon(feature.icon, color: iconColor, size: 30),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            feature.title,
                            style: textTheme.titleMedium?.copyWith(
                              color: titleColor,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            feature.description,
                            style: textTheme.bodySmall?.copyWith(
                              color: bodyColor,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: arrowBox,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: arrowColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
