import 'package:material_ui/material_ui.dart';

import '../../core/database/database_scope.dart';
import '../../core/storage/app_preferences.dart';
import '../documents/document_detail_screen.dart';
import '../documents/document_repository.dart';
import '../expenses/card_expenses_screen.dart';
import '../expenses/expense_repository.dart';
import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/empty_message.dart';
import 'reminder_form_screen.dart';
import 'reminder_notifications.dart';
import 'reminder_repository.dart';
import 'reminder_style.dart';

enum ReminderGroup {
  today('Hoy'),
  tomorrow('Mañana'),
  week('Esta semana'),
  month('Este mes'),
  later('Más adelante'),
  paused('En pausa'),
  past('Pasados');

  const ReminderGroup(this.label);

  final String label;

  static ReminderGroup of(Reminder reminder, [DateTime? now]) {
    if (reminder.doneAt != null) return past;
    final days = ReminderSchedule.daysUntil(reminder, now);
    if (days == null) return past;
    if (!reminder.enabled) return paused;
    if (days == 0) return today;
    if (days == 1) return tomorrow;
    if (days < 7) return week;
    if (days < 31) return month;
    return later;
  }
}

String reminderWhen(Reminder reminder, [DateTime? now]) {
  final next = ReminderSchedule.next(reminder, now);
  if (next == null) {
    return reminder.doneAt != null
        ? 'Hecho'
        : 'Fue el ${formatDate(reminder.startsAt)}';
  }
  final years = ReminderSchedule.yearsAt(reminder, next);
  return [
    formatWeekdayDate(next),
    formatTime(next),
    if (years != null)
      reminder.kind == ReminderKind.birthday
          ? 'cumple $years'
          : '$years ${years == 1 ? 'año' : 'años'}',
    if (reminder.repeat != ReminderRepeat.none && years == null)
      reminder.repeat.label.toLowerCase(),
  ].join(' · ');
}

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen>
    with WidgetsBindingObserver {
  ReminderRepository? _repository;
  Stream<List<Reminder>>? _reminders;
  NotificationAccess? _access;
  int _check = 0;
  ReminderKind? _filter;

  ReminderRepository get _repo => _repository!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAccess();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_repository == null) {
      _repository = ReminderRepository(DatabaseScope.of(context));
      _reminders = _repo.watchAll();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkAccess(watch: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _checkAccess({bool watch = false}) async {
    final check = ++_check;
    final tries = watch ? 12 : 1;
    for (var i = 0; i < tries; i++) {
      if (i > 0) await Future<void>.delayed(const Duration(milliseconds: 800));
      if (!mounted || check != _check) return;
      final value = await ReminderNotifications.instance.access();
      if (!mounted || check != _check) return;
      if (value != _access) {
        final improved = _access != null && value.index < _access!.index;
        setState(() => _access = value);
        if (improved) {
          ReminderNotifications.instance.sync(await _repo.loadAll());
        }
      }
      if (value == NotificationAccess.granted) return;
    }
  }

  void _toast(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _open([Reminder? reminder]) async {
    final cardId = reminder?.cardId;
    if (cardId != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CardExpensesScreen(
            repository: ExpenseRepository(DatabaseScope.of(context)),
            cardId: cardId,
            initialMonth: monthOf(DateTime.now()),
          ),
        ),
      );
      return;
    }
    final documentId = reminder?.documentId;
    if (documentId != null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DocumentDetailScreen(
            repository: DocumentRepository(DatabaseScope.of(context)),
            documentId: documentId,
          ),
        ),
      );
      return;
    }
    final saved = await Navigator.of(context).push<Reminder>(
      MaterialPageRoute(
        builder: (_) =>
            ReminderFormScreen(repository: _repo, initial: reminder),
      ),
    );
    if (saved == null || !mounted) return;
    _checkAccess(watch: true);
    _toast(reminder == null ? 'Recordatorio guardado' : 'Cambios guardados');
  }

  Future<void> _delete(Reminder reminder) async {
    await _repo.delete(reminder.id);
    if (!mounted) return;
    _toast(
      '"${reminder.title}" se eliminó',
      action: SnackBarAction(
        label: 'Deshacer',
        onPressed: () => _repo.restore(reminder),
      ),
    );
  }

  Future<void> _fixAccess(NotificationAccess access) async {
    if (access == NotificationAccess.denied) {
      final granted = await ReminderNotifications.instance.requestPermission();
      if (!granted && mounted) {
        _toast(
          'Actívalas en los ajustes del celular, en Pocket › Notificaciones',
        );
      }
    } else {
      await ReminderNotifications.instance.requestExact();
    }
    if (mounted) _checkAccess(watch: true);
  }

  Future<void> _setLockScreenText(bool show) async {
    await PreferencesScope.of(context).setReminderTextOnLockScreen(show);
    ReminderNotifications.instance.showOnLockScreen = show;
    await ReminderNotifications.instance.sync(await _repo.loadAll());
    if (!mounted) return;
    _toast(
      show
          ? 'Los avisos se leerán completos aunque el celular esté bloqueado'
          : 'Con el celular bloqueado, los avisos ocultarán su texto',
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Reminder>>(
      stream: _reminders,
      builder: (context, snapshot) {
        final all = snapshot.data;
        final hasAny = all != null && all.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Recordatorios'),
            actions: [
              if (ReminderNotifications.instance.canHideOnLockScreen)
                PopupMenuButton<bool>(
                  tooltip: 'Más opciones',
                  onSelected: _setLockScreenText,
                  itemBuilder: (context) {
                    final show = PreferencesScope.of(context)
                        .reminderTextOnLockScreen;
                    return [
                      CheckedPopupMenuItem(
                        value: !show,
                        checked: show,
                        child: const Text(
                          'Ver el texto con el celular bloqueado',
                        ),
                      ),
                    ];
                  },
                ),
            ],
          ),
          floatingActionButton: hasAny
              ? FloatingActionButton.extended(
                  onPressed: _open,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Recordatorio'),
                )
              : null,
          body: snapshot.hasError
              ? const Center(
                  child: EmptyMessage(
                    icon: Icons.error_outline_rounded,
                    title: 'No se pudieron cargar tus recordatorios',
                    body: 'Cierra y vuelve a abrir esta pantalla.',
                  ),
                )
              : all == null
              ? const Center(child: CircularProgressIndicator())
              : !hasAny
              ? Center(
                  child: SingleChildScrollView(
                    child: EmptyMessage(
                      icon: Icons.notifications_active_rounded,
                      title: 'Que no se te pase nada',
                      body:
                          'Guarda cumpleaños, aniversarios, pagos y '
                          'pendientes. Te aviso en tu celular el día y a la '
                          'hora que elijas, sin internet.',
                      action: 'Agregar recordatorio',
                      onAction: _open,
                    ),
                  ),
                )
              : _List(
                  reminders: all,
                  filter: _filter,
                  access: _access,
                  onFilter: (kind) => setState(() => _filter = kind),
                  onFixAccess: _fixAccess,
                  onOpen: _open,
                  onDelete: _delete,
                  onToggle: (r) => _repo.setEnabled(r.id, !r.enabled),
                  onDone: (r) => _repo.setDone(r.id, r.doneAt == null),
                ),
        );
      },
    );
  }
}

class _List extends StatelessWidget {
  const _List({
    required this.reminders,
    required this.filter,
    required this.access,
    required this.onFilter,
    required this.onFixAccess,
    required this.onOpen,
    required this.onDelete,
    required this.onToggle,
    required this.onDone,
  });

  final List<Reminder> reminders;
  final ReminderKind? filter;
  final NotificationAccess? access;
  final ValueChanged<ReminderKind?> onFilter;
  final ValueChanged<NotificationAccess> onFixAccess;
  final ValueChanged<Reminder> onOpen;
  final ValueChanged<Reminder> onDelete;
  final ValueChanged<Reminder> onToggle;
  final ValueChanged<Reminder> onDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final used = ReminderKind.values
        .where((k) => reminders.any((r) => r.kind == k))
        .toList();
    final visible = [
      for (final r in reminders)
        if (filter == null || r.kind == filter) r,
    ];
    DateTime sortKey(Reminder r) =>
        ReminderSchedule.next(r, now) ?? r.doneAt ?? r.startsAt;
    final groups = <ReminderGroup, List<Reminder>>{};
    for (final r in visible) {
      groups.putIfAbsent(ReminderGroup.of(r, now), () => []).add(r);
    }
    for (final entry in groups.entries) {
      entry.value.sort(
        (a, b) => entry.key == ReminderGroup.past
            ? sortKey(b).compareTo(sortKey(a))
            : sortKey(a).compareTo(sortKey(b)),
      );
    }
    Reminder? hero;
    DateTime? heroAt;
    for (final r in visible) {
      if (!r.enabled || r.doneAt != null) continue;
      final upcoming = ReminderSchedule.occurrencesFrom(r, now).firstOrNull;
      if (upcoming == null) continue;
      if (heroAt == null || upcoming.isBefore(heroAt)) {
        hero = r;
        heroAt = upcoming;
      }
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        96 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (access case final value? when value != NotificationAccess.granted)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _AccessBanner(
              access: value,
              onFix: () => onFixAccess(value),
            ),
          ),
        if (hero != null) ...[
          _NextCard(reminder: hero, next: heroAt!, onTap: () => onOpen(hero!)),
          const SizedBox(height: 14),
        ],
        if (used.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Todos'),
                  selected: filter == null,
                  onSelected: (_) => onFilter(null),
                ),
                for (final kind in used)
                  ChoiceChip(
                    avatar: Icon(
                      kind.icon,
                      size: 18,
                      color: kind == filter ? null : kind.color,
                    ),
                    label: Text(kind.label),
                    selected: kind == filter,
                    onSelected: (_) => onFilter(kind),
                  ),
              ],
            ),
          ),
        for (final group in ReminderGroup.values)
          if (groups[group] case final list? when list.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 10),
              child: Text(
                '${group.label} (${list.length})',
                style: textTheme.titleSmall?.copyWith(
                  color: group == ReminderGroup.today
                      ? colors.accent
                      : colors.textSecondary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final reminder in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ReminderTile(
                  reminder: reminder,
                  now: now,
                  onTap: () => onOpen(reminder),
                  onDelete: () => onDelete(reminder),
                  onToggle: () => onToggle(reminder),
                  onDone: () => onDone(reminder),
                ),
              ),
          ],
      ],
    );
  }
}

class _AccessBanner extends StatelessWidget {
  const _AccessBanner({required this.access, required this.onFix});

  final NotificationAccess access;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final tint = Colors.amber.shade700;
    final denied = access == NotificationAccess.denied;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 6),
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
            spacing: 12,
            children: [
              Icon(
                denied ? Icons.notifications_off_rounded : Icons.alarm_rounded,
                color: tint,
              ),
              Expanded(
                child: Text(
                  denied
                      ? 'Las notificaciones están apagadas, así que no te '
                            'llegarán los avisos.'
                      : 'Los avisos pueden llegar unos minutos tarde. '
                            'Permite las alarmas para que lleguen a la hora '
                            'exacta.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onFix,
              child: Text(denied ? 'Activar' : 'Permitir alarmas'),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextCard extends StatelessWidget {
  const _NextCard({
    required this.reminder,
    required this.next,
    required this.onTap,
  });

  final Reminder reminder;
  final DateTime next;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final kind = reminder.kind;
    final now = DateTime.now();
    final days = DateTime(
      next.year,
      next.month,
      next.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    final years = ReminderSchedule.yearsAt(reminder, next);
    final headline = switch (days) {
      0 => '¡Es hoy!',
      1 => 'Mañana',
      _ => 'En $days días',
    };
    final hsl = HSLColor.fromColor(kind.color);
    final deep = hsl
        .withLightness((hsl.lightness - 0.18).clamp(0.0, 1.0))
        .toColor();

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kind.color, deep],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                right: -20,
                bottom: -26,
                child: Icon(
                  kind.icon,
                  size: 130,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lo que sigue',
                      style: textTheme.labelLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      reminder.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        formatWeekdayDate(next),
                        formatTime(next),
                        if (years != null)
                          kind == ReminderKind.birthday
                              ? 'cumple $years años'
                              : '$years años',
                      ].join(' · '),
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        headline,
                        style: textTheme.titleMedium?.copyWith(
                          color: deep,
                          fontWeight: FontWeight.w800,
                        ),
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

enum _Action { edit, pause, done, delete }

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.reminder,
    required this.now,
    required this.onTap,
    required this.onDelete,
    required this.onToggle,
    required this.onDone,
  });

  final Reminder reminder;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onToggle;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final kind = reminder.kind;
    final days = ReminderSchedule.daysUntil(reminder, now);
    final inactive = !reminder.enabled || days == null;
    final fromCard = reminder.cardId != null;
    final fromDocument = reminder.documentId != null || fromCard;
    final oneTime = reminder.repeat == ReminderRepeat.none && !fromDocument;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              Opacity(
                opacity: inactive ? 0.5 : 1,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: kind.color.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(kind.icon, color: kind.color, size: 22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: inactive
                            ? colors.textSecondary
                            : colors.textPrimary,
                        fontWeight: FontWeight.w700,
                        decoration: reminder.doneAt != null
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Text(
                      reminderWhen(reminder, now),
                      maxLines: 2,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (days != null && reminder.enabled)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: days == 0 ? colors.button : colors.tile,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    days == 0 ? 'Hoy' : '$days d',
                    style: textTheme.labelMedium?.copyWith(
                      color: days == 0 ? colors.onButton : colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              PopupMenuButton<_Action>(
                tooltip: 'Opciones',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: colors.textSecondary,
                  size: 20,
                ),
                onSelected: (action) => switch (action) {
                  _Action.edit => onTap(),
                  _Action.pause => onToggle(),
                  _Action.done => onDone(),
                  _Action.delete => onDelete(),
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _Action.edit,
                    child: Text(
                      fromCard
                          ? 'Ver tarjeta'
                          : fromDocument
                          ? 'Ver documento'
                          : 'Editar',
                    ),
                  ),
                  if (reminder.doneAt == null && days != null)
                    PopupMenuItem(
                      value: _Action.pause,
                      child: Text(
                        reminder.enabled ? 'Pausar avisos' : 'Reanudar avisos',
                      ),
                    ),
                  if (oneTime)
                    PopupMenuItem(
                      value: _Action.done,
                      child: Text(
                        reminder.doneAt == null
                            ? 'Marcar como hecho'
                            : 'Marcar como pendiente',
                      ),
                    ),
                  if (!fromDocument)
                    const PopupMenuItem(
                      value: _Action.delete,
                      child: Text('Eliminar'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
