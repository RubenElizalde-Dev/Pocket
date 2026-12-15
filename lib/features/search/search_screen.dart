import 'package:material_ui/material_ui.dart';

import '../../core/database/database_scope.dart';
import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/money.dart';
import '../documents/document_detail_screen.dart';
import '../documents/document_repository.dart';
import '../documents/document_widgets.dart';
import '../expenses/card_expenses_screen.dart';
import '../expenses/expense_repository.dart';
import '../expenses/subscription_form_screen.dart';
import '../passwords/password_detail_sheet.dart';
import '../passwords/password_entry.dart';
import '../passwords/password_form_screen.dart';
import '../passwords/password_repository.dart';
import '../passwords/password_vault.dart';
import '../reminders/reminder_form_screen.dart';
import '../reminders/reminder_repository.dart';
import '../reminders/reminders_screen.dart';
import '../trips/trip_detail_screen.dart';
import '../trips/trip_repository.dart';
import 'global_search.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  final Set<String> _expanded = {};
  PocketDatabase? _db;
  SearchData? _data;

  PocketDatabase get _database => _db!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_db == null) {
      _db = DatabaseScope.of(context);
      _reload();
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    try {
      final data = await SearchData.load(_database);
      if (mounted) setState(() => _data = data);
    } catch (_) {
      if (mounted) setState(() => _data = const SearchData());
    }
  }

  void _useExample(String text) {
    _query.text = text;
    _query.selection = TextSelection.collapsed(offset: text.length);
    setState(_expanded.clear);
  }

  void _toast(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _push(Widget screen) async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await _reload();
  }

  Future<void> _openPassword(PasswordEntry entry) async {
    FocusScope.of(context).unfocus();
    final repo = PasswordRepository(_database, vault: entry.vault);
    final action = await showPasswordDetail(
      context,
      entry,
      repo.watchHistory(entry.id),
      onFavoriteChanged: (favorite) => repo.setFavorite(entry.id, favorite),
      onCopied: () => repo.recordCopy(entry.id),
    );
    if (!mounted) return;
    switch (action) {
      case PasswordDetailAction.edit:
        final edited = await Navigator.of(context).push<PasswordEntry>(
          MaterialPageRoute(builder: (_) => PasswordFormScreen(initial: entry)),
        );
        if (edited == null) break;
        try {
          await repo.save(edited);
          if (mounted) _toast('Cambios guardados');
        } catch (_) {
          if (mounted) _toast('No se pudo guardar. Intenta de nuevo.');
        }
      case PasswordDetailAction.delete:
        await repo.moveToTrash(entry.id);
        if (mounted) {
          _toast(
            '"${entry.title}" se movió a la papelera',
            action: SnackBarAction(
              label: 'Deshacer',
              onPressed: () async {
                await repo.restore(entry.id);
                await _reload();
              },
            ),
          );
        }
      case null:
        break;
    }
    await _reload();
  }

  void _openCard(String cardId, [DateTime? month]) => _push(
    CardExpensesScreen(
      repository: ExpenseRepository(_database),
      cardId: cardId,
      initialMonth: monthOf(month ?? DateTime.now()),
    ),
  );

  void _openSubscription(Subscription sub) => _push(
    SubscriptionFormScreen(
      repository: ExpenseRepository(_database),
      cards: _data!.cards,
      initial: sub,
    ),
  );

  void _openTrip(String tripId) => _push(
    TripDetailScreen(repository: TripRepository(_database), tripId: tripId),
  );

  void _openDocument(String id) => _push(
    DocumentDetailScreen(
      repository: DocumentRepository(_database),
      documentId: id,
    ),
  );

  void _openReminder(Reminder reminder) {
    final documentId = reminder.documentId;
    final cardId = reminder.cardId;
    if (documentId != null) return _openDocument(documentId);
    if (cardId != null) return _openCard(cardId);
    _push(
      ReminderFormScreen(
        repository: ReminderRepository(_database),
        initial: reminder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final data = _data;
    final query = _query.text.trim();
    final results = data == null || query.isEmpty
        ? const SearchResults()
        : data.search(query);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _query,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(_expanded.clear),
            decoration: InputDecoration(
              hintText: 'Netflix, pasaporte, Cancún…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Borrar búsqueda',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() {
                        _query.clear();
                        _expanded.clear();
                      }),
                    ),
            ),
          ),
        ),
      ),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : query.isEmpty
          ? _Intro(onExample: _useExample)
          : results.isEmpty
          ? _Hint(
              icon: Icons.search_off_rounded,
              title: 'Sin resultados para "$query"',
              body: 'Revisa cómo lo escribiste o prueba con otra palabra.',
            )
          : ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                Text(
                  results.total == 1
                      ? '1 resultado'
                      : '${results.total} resultados',
                  style: textTheme.labelLarge?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                ..._sections(data, results),
              ],
            ),
    );
  }

  List<Widget> _sections(SearchData data, SearchResults results) {
    final now = DateTime.now();
    final sections = <(SearchSection, List<Widget>)>[
      (
        SearchSection.passwords,
        [
          for (final p in results.passwords)
            _ResultTile(
              icon: p.vault == PasswordVault.work
                  ? Icons.work_rounded
                  : Icons.key_rounded,
              color: const Color(0xFFFF8A3D),
              title: p.title,
              subtitle: [
                if (p.vault == PasswordVault.work) 'Trabajo',
                if (p.username.isNotEmpty)
                  p.username
                else if (p.website.isNotEmpty)
                  p.website,
              ].join(' · '),
              onTap: () => _openPassword(p),
            ),
        ],
      ),
      (
        SearchSection.expenses,
        [
          for (final c in results.cards)
            _ResultTile(
              icon: Icons.credit_card_rounded,
              color: c.color.color,
              title: c.name,
              subtitle: [
                'Tarjeta',
                if (c.bank.isNotEmpty) c.bank,
                if (c.lastDigits.isNotEmpty) '•••• ${c.lastDigits}',
              ].join(' · '),
              onTap: () => _openCard(c.id),
            ),
          for (final s in results.subscriptions)
            _ResultTile(
              icon: Icons.autorenew_rounded,
              color: s.category.color,
              title: s.name,
              subtitle: [
                'Suscripción',
                '${formatMoney(s.amount)} al mes',
                ?data.card(s.cardId)?.name,
                if (!s.active) 'En pausa',
              ].join(' · '),
              onTap: () => _openSubscription(s),
            ),
          for (final e in results.expenses)
            _ResultTile(
              icon: e.category.icon,
              color: e.category.color,
              title: e.description,
              subtitle: [
                formatDate(e.spentAt),
                ?data.card(e.cardId)?.name,
                if (e.installments > 1) '${e.installments} MSI',
              ].join(' · '),
              trailing: formatMoney(e.amount),
              onTap: () => _openCard(e.cardId, e.spentAt),
            ),
        ],
      ),
      (
        SearchSection.trips,
        [
          for (final t in results.trips)
            _ResultTile(
              icon: t.kind.icon,
              color: t.kind.color,
              title: t.name,
              subtitle: 'Viaje · ${formatDateRange(t.startDate, t.endDate)}',
              onTap: () => _openTrip(t.id),
            ),
          for (final p in results.plans)
            _ResultTile(
              icon: p.kind.icon,
              color: p.kind.color,
              title: p.title,
              subtitle: [
                'En ${data.trip(p.tripId)!.name}',
                p.kind.label,
                formatDate(p.startsAt),
              ].join(' · '),
              onTap: () => _openTrip(p.tripId),
            ),
        ],
      ),
      (
        SearchSection.reminders,
        [
          for (final r in results.reminders)
            _ResultTile(
              icon: r.kind.icon,
              color: r.kind.color,
              title: r.title,
              subtitle: reminderWhen(r, now),
              onTap: () => _openReminder(r),
            ),
        ],
      ),
      (
        SearchSection.documents,
        [
          for (final d in results.documents)
            _ResultTile(
              icon: d.kind.icon,
              color: d.kind.color,
              title: d.title,
              subtitle: [
                d.kind.label,
                if (d.holder.isNotEmpty) d.holder,
                if (d.number.isNotEmpty) maskNumber(d.number),
                DocumentExpiry.of(d, now).label,
              ].join(' · '),
              onTap: () => _openDocument(d.id),
            ),
        ],
      ),
    ];

    return [
      for (final (section, tiles) in sections)
        if (tiles.isNotEmpty)
          _Section(
            title: section.label,
            tiles: tiles,
            expanded: _expanded.contains(section.name),
            onExpand: () => setState(() => _expanded.add(section.name)),
          ),
    ];
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.tiles,
    required this.expanded,
    required this.onExpand,
  });

  static const preview = 5;

  final String title;
  final List<Widget> tiles;
  final bool expanded;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final visible = expanded ? tiles : tiles.take(preview).toList();
    final hidden = tiles.length - visible.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 10),
          child: Text(
            '$title (${tiles.length})',
            style: textTheme.titleMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 68,
                    color: colors.textSecondary.withValues(alpha: 0.12),
                  ),
                visible[i],
              ],
              if (hidden > 0)
                TextButton(onPressed: onExpand, child: Text('Ver $hidden más')),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final end = trailing;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.titleSmall?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: subtitle.isEmpty
          ? null
          : Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
      trailing: end == null
          ? Icon(Icons.chevron_right_rounded, color: colors.textSecondary)
          : Text(
              end,
              style: textTheme.titleSmall?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.onExample});

  static const examples = ['Netflix', 'Pasaporte', 'Cumpleaños', 'Súper'];

  static const places = [
    (Icons.key_rounded, 'Contraseñas', 'Nombre, usuario o sitio web'),
    (Icons.credit_card_rounded, 'Gastos', 'Tarjetas, suscripciones y compras'),
    (Icons.flight_takeoff_rounded, 'Viajes', 'Destinos, vuelos y hoteles'),
    (Icons.notifications_active_rounded, 'Recordatorios', 'Cumpleaños, pagos'),
    (Icons.badge_rounded, 'Documentos', 'INE, pasaporte, pólizas'),
  ];

  final ValueChanged<String> onExample;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          'Busca en todo Pocket a la vez',
          style: textTheme.titleLarge?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Escribe una palabra arriba. Pocket la busca en todas tus '
          'herramientas y te muestra dónde aparece. Toca un resultado para '
          'abrirlo.',
          style: textTheme.bodyMedium?.copyWith(
            color: colors.textSecondary,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Prueba con',
          style: textTheme.labelLarge?.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final example in examples)
              ActionChip(
                avatar: const Icon(Icons.search_rounded, size: 18),
                label: Text(example),
                onPressed: () => onExample(example),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'Dónde busca',
          style: textTheme.labelLarge?.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            children: [
              for (final (icon, title, detail) in places)
                ListTile(
                  leading: Icon(icon, color: colors.accent),
                  title: Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    detail,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Icon(Icons.lock_rounded, size: 16, color: colors.textSecondary),
            Expanded(
              child: Text(
                'La búsqueda se hace dentro de tu celular, sin internet. '
                'Nunca busca dentro de tus contraseñas.',
                style: textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Icon(icon, size: 52, color: colors.accent),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              body,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
