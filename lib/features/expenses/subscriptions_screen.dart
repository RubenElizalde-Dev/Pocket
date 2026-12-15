import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/empty_message.dart';
import 'expense_category.dart';
import 'expense_repository.dart';
import 'subscription_form_screen.dart';

Future<void> openSubscriptionForm(
  BuildContext context,
  ExpenseRepository repository,
  List<PaymentCard> cards, [
  Subscription? initial,
]) async {
  final saved = await Navigator.of(context).push<Subscription>(
    MaterialPageRoute(
      builder: (_) => SubscriptionFormScreen(
        repository: repository,
        cards: cards,
        initial: initial,
      ),
    ),
  );
  if (saved == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          initial == null
              ? '${saved.name} se registrará solo cada mes'
              : 'Cambios guardados',
        ),
      ),
    );
}

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({super.key, required this.repository});

  final ExpenseRepository repository;

  @override
  State<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends State<SubscriptionsScreen> {
  late final Stream<ExpenseBook> _book = widget.repository.watchBook();

  ExpenseRepository get _repo => widget.repository;

  Future<void> _delete(Subscription sub) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Quitar ${sub.name}?'),
        content: const Text(
          'Ya no se registrará cada mes. Los cobros que ya están en tus gastos '
          'se quedan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _repo.deleteSubscription(sub.id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return StreamBuilder<ExpenseBook>(
      stream: _book,
      builder: (context, snapshot) {
        final book = snapshot.data;
        final subs = book?.subscriptions ?? const <Subscription>[];
        final active = subs.where((s) => s.active).toList();
        final paused = subs.where((s) => !s.active).toList();
        final monthly = SubscriptionSchedule.monthlyTotal(subs);
        final now = DateTime.now();
        active.sort(
          (a, b) => SubscriptionSchedule.next(
            a,
            now,
          )!.compareTo(SubscriptionSchedule.next(b, now)!),
        );

        Widget tile(Subscription sub) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _SubscriptionTile(
            subscription: sub,
            card: book!.card(sub.cardId),
            onTap: () => openSubscriptionForm(context, _repo, book.cards, sub),
            onToggle: () => _repo.setSubscriptionActive(sub, !sub.active),
            onDelete: () => _delete(sub),
          ),
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Suscripciones')),
          floatingActionButton: book == null || subs.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () =>
                      openSubscriptionForm(context, _repo, book.cards),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Suscripción'),
                ),
          body: book == null
              ? const Center(child: CircularProgressIndicator())
              : subs.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    child: EmptyMessage(
                      icon: Icons.autorenew_rounded,
                      title: 'Lo que pagas cada mes',
                      body:
                          'Agrega Netflix, Spotify, el gimnasio o el internet. '
                          'Pocket los registra solos en tus gastos el día del '
                          'cobro.',
                      action: 'Agregar suscripción',
                      onAction: () =>
                          openSubscriptionForm(context, _repo, book.cards),
                    ),
                  ),
                )
              : ListView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    8,
                    20,
                    96 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: colors.hero,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pagas cada mes',
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.onHero.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            formatMoney(monthly),
                            style: textTheme.displaySmall?.copyWith(
                              color: colors.onHero,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Son ${formatMoney(monthly * 12, showCents: false)} '
                            'al año en ${active.length} '
                            '${active.length == 1 ? 'suscripción' : 'suscripciones'}.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.onHero,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    for (final sub in active) tile(sub),
                    if (paused.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 10),
                        child: Text(
                          'En pausa',
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      for (final sub in paused) tile(sub),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _SubscriptionTile extends StatelessWidget {
  const _SubscriptionTile({
    required this.subscription,
    required this.card,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  final Subscription subscription;
  final PaymentCard? card;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final sub = subscription;
    final next = SubscriptionSchedule.next(sub, DateTime.now());
    final category = sub.category;
    final details = [
      ?card?.name,
      next == null ? 'En pausa' : 'Cobro el ${formatDayMonth(next)}',
    ].join(' · ');

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(category.icon, color: category.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sub.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: sub.active
                            ? colors.textPrimary
                            : colors.textSecondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Row(
                      children: [
                        if (card != null) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: card!.color.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            details,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                formatMoney(sub.amount),
                style: textTheme.titleSmall?.copyWith(
                  color: sub.active ? colors.textPrimary : colors.textSecondary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              PopupMenuButton<int>(
                tooltip: 'Opciones',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: colors.textSecondary,
                  size: 20,
                ),
                onSelected: (v) => switch (v) {
                  0 => onTap(),
                  1 => onToggle(),
                  _ => onDelete(),
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 0, child: Text('Editar')),
                  PopupMenuItem(
                    value: 1,
                    child: Text(sub.active ? 'Pausar' : 'Reanudar'),
                  ),
                  const PopupMenuItem(value: 2, child: Text('Quitar')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SubscriptionsSummaryTile extends StatelessWidget {
  const SubscriptionsSummaryTile({
    super.key,
    required this.subscriptions,
    required this.onTap,
  });

  final List<Subscription> subscriptions;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final active = subscriptions.where((s) => s.active).toList();
    final monthly = SubscriptionSchedule.monthlyTotal(subscriptions);
    final names = active.map((s) => s.name).take(3).join(', ');

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ExpenseCategory.subscriptions.color.withValues(
                    alpha: 0.16,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.autorenew_rounded,
                  color: ExpenseCategory.subscriptions.color,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active.isEmpty
                          ? 'Suscripciones'
                          : 'Suscripciones · ${formatMoney(monthly)} al mes',
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      active.isEmpty
                          ? 'Netflix, Spotify… se registran solas cada mes'
                          : active.length > 3
                          ? '$names y ${active.length - 3} más'
                          : names,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
