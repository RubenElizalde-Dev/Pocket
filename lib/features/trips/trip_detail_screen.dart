import 'package:material_ui/material_ui.dart';

import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/secure_clipboard.dart';
import '../../core/widgets/empty_message.dart';
import 'plan_form_screen.dart';
import 'trip_form_screen.dart';
import 'trip_repository.dart';
import 'trip_widgets.dart';

enum _Tab { plans, packing }

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({
    super.key,
    required this.repository,
    required this.tripId,
  });

  final TripRepository repository;
  final String tripId;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late final Stream<TripDetails?> _details = widget.repository.watchTrip(
    widget.tripId,
  );
  final _newItem = TextEditingController();
  _Tab _tab = _Tab.plans;
  bool _deleting = false;

  TripRepository get _repo => widget.repository;

  @override
  void dispose() {
    _newItem.dispose();
    super.dispose();
  }

  void _toast(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _editTrip(Trip trip) => Navigator.of(context).push(
    MaterialPageRoute<Trip>(
      builder: (_) => TripFormScreen(repository: _repo, initial: trip),
    ),
  );

  Future<void> _deleteTrip(Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar "${trip.name}"?'),
        content: const Text(
          'Se eliminarán también su itinerario y su maleta. '
          'No se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _deleting = true);
    try {
      await _repo.deleteTrip(trip.id);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Viaje "${trip.name}" eliminado')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _deleting = false);
      _toast('No se pudo eliminar. Intenta de nuevo.');
    }
  }

  Future<void> _openPlan(Trip trip, {TripPlan? plan, DateTime? day}) async {
    final saved = await Navigator.of(context).push<TripPlan>(
      MaterialPageRoute(
        builder: (_) => PlanFormScreen(
          repository: _repo,
          trip: trip,
          initial: plan,
          day: day,
        ),
      ),
    );
    if (saved != null && mounted) {
      _toast(plan == null ? 'Plan agregado' : 'Cambios guardados');
    }
  }

  Future<void> _deletePlan(TripPlan plan) async {
    try {
      await _repo.deletePlan(plan.id);
    } catch (_) {
      _toast('No se pudo eliminar. Intenta de nuevo.');
      return;
    }
    if (!mounted) return;
    _toast(
      '"${plan.title}" se eliminó',
      action: SnackBarAction(
        label: 'Deshacer',
        onPressed: () => _repo.restorePlan(plan),
      ),
    );
  }

  Future<void> _copy(TripPlan plan) async {
    await SecureClipboard.copy(plan.confirmation);
    if (mounted) _toast('Clave copiada. Se borra en 30 segundos.');
  }

  Future<void> _addItem(Trip trip) async {
    final label = _newItem.text.trim();
    if (label.isEmpty) return;
    _newItem.clear();
    try {
      await _repo.addPackingItem(trip.id, label);
    } catch (_) {
      _toast('No se pudo agregar. Intenta de nuevo.');
    }
  }

  Future<void> _addSuggestions(Trip trip) async {
    final added = await _repo.addSuggestions(trip.id, trip.kind);
    if (!mounted) return;
    _toast(
      added == 0
          ? 'Ya tienes todas las sugerencias'
          : 'Se agregaron $added cosas a la maleta',
    );
  }

  Future<void> _deleteItem(PackingItem item) async {
    await _repo.deletePackingItem(item.id);
    if (!mounted) return;
    _toast(
      '"${item.label}" se quitó',
      action: SnackBarAction(
        label: 'Deshacer',
        onPressed: () => _repo.restorePackingItem(item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<TripDetails?>(
      stream: _details,
      builder: (context, snapshot) {
        final details = snapshot.data;
        if (details == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child:
                  _deleting ||
                      snapshot.connectionState == ConnectionState.waiting
                  ? const CircularProgressIndicator()
                  : const Text('Este viaje ya no existe'),
            ),
          );
        }
        final trip = details.trip;

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: 'Editar viaje',
                onPressed: () => _editTrip(trip),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Eliminar viaje',
                onPressed: () => _deleteTrip(trip),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          floatingActionButton: _tab == _Tab.plans
              ? FloatingActionButton.extended(
                  onPressed: () => _openPlan(trip),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Plan'),
                )
              : null,
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              96 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              TripHero(
                trip: trip,
                plans: details.plans.length,
                packed: details.packed,
                packing: details.packing.length,
              ),
              if (trip.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                _NotesCard(notes: trip.notes),
              ],
              const SizedBox(height: 16),
              SegmentedButton<_Tab>(
                segments: const [
                  ButtonSegment(
                    value: _Tab.plans,
                    icon: Icon(Icons.event_note_rounded),
                    label: Text('Itinerario'),
                  ),
                  ButtonSegment(
                    value: _Tab.packing,
                    icon: Icon(Icons.luggage_rounded),
                    label: Text('Maleta'),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (value) =>
                    setState(() => _tab = value.first),
              ),
              const SizedBox(height: 16),
              if (_tab == _Tab.plans)
                _Itinerary(
                  details: details,
                  onAdd: (day) => _openPlan(trip, day: day),
                  onEdit: (plan) => _openPlan(trip, plan: plan),
                  onCopy: _copy,
                  onDelete: _deletePlan,
                )
              else
                _Packing(
                  details: details,
                  controller: _newItem,
                  onAdd: () => _addItem(trip),
                  onSuggest: () => _addSuggestions(trip),
                  onToggle: (item) => _repo.setPacked(item.id, !item.packed),
                  onDelete: _deleteItem,
                  onUnpackAll: () => _repo.unpackAll(trip.id),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Icon(Icons.notes_rounded, size: 20, color: colors.accent),
          Expanded(
            child: Text(
              notes,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Itinerary extends StatelessWidget {
  const _Itinerary({
    required this.details,
    required this.onAdd,
    required this.onEdit,
    required this.onCopy,
    required this.onDelete,
  });

  final TripDetails details;
  final ValueChanged<DateTime> onAdd;
  final ValueChanged<TripPlan> onEdit;
  final ValueChanged<TripPlan> onCopy;
  final ValueChanged<TripPlan> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final trip = details.trip;
    if (details.plans.isEmpty) {
      return EmptyMessage(
        icon: Icons.event_note_rounded,
        title: 'Arma tu itinerario',
        body:
            'Guarda vuelos, hospedaje, tours y reservaciones con su clave, '
            'ordenados por día.',
        action: 'Agregar plan',
        onAction: () => onAdd(trip.startDate),
      );
    }
    final length = TripStatus.of(trip).length;
    final today = dayOf(DateTime.now());

    String header(DateTime day) {
      final number = details.dayNumber(day);
      if (number < 1) return 'Antes del viaje · ${formatWeekdayDate(day)}';
      if (number > length) return 'Después · ${formatWeekdayDate(day)}';
      return 'Día $number · ${formatWeekdayDate(day)}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in details.plansByDay.entries) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    header(entry.key),
                    style: textTheme.labelLarge?.copyWith(
                      color: entry.key == today
                          ? colors.accent
                          : colors.textSecondary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (entry.key == today)
                  Text(
                    'HOY',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.accent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            ),
          ),
          for (final plan in entry.value)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PlanTile(
                plan: plan,
                onTap: () => onEdit(plan),
                onCopy: () => onCopy(plan),
                onDelete: () => onDelete(plan),
              ),
            ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _Packing extends StatelessWidget {
  const _Packing({
    required this.details,
    required this.controller,
    required this.onAdd,
    required this.onSuggest,
    required this.onToggle,
    required this.onDelete,
    required this.onUnpackAll,
  });

  final TripDetails details;
  final TextEditingController controller;
  final VoidCallback onAdd;
  final VoidCallback onSuggest;
  final ValueChanged<PackingItem> onToggle;
  final ValueChanged<PackingItem> onDelete;
  final VoidCallback onUnpackAll;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final items = details.packing;
    final packed = details.packed;
    final done = items.isNotEmpty && packed == items.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (items.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  done
                      ? '¡Maleta lista!'
                      : '$packed de ${items.length} en la maleta',
                  style: textTheme.titleSmall?.copyWith(
                    color: done ? Colors.green.shade600 : colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (packed > 0)
                TextButton(
                  onPressed: onUnpackAll,
                  child: const Text('Desmarcar todo'),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: packed / items.length,
              backgroundColor: colors.tile,
              color: done ? Colors.green.shade500 : colors.button,
            ),
          ),
          const SizedBox(height: 14),
        ],
        TextField(
          controller: controller,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onAdd(),
          decoration: InputDecoration(
            hintText: 'Agregar algo a la maleta',
            prefixIcon: const Icon(Icons.add_task_rounded),
            suffixIcon: IconButton(
              tooltip: 'Agregar',
              onPressed: onAdd,
              icon: Icon(Icons.add_circle_rounded, color: colors.accent),
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onSuggest,
          icon: Icon(details.trip.kind.icon),
          label: Text(
            'Sugerencias para viaje de '
            '${details.trip.kind.label.toLowerCase()}',
          ),
        ),
        const SizedBox(height: 14),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Material(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onToggle(item),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Checkbox(
                        value: item.packed,
                        onChanged: (_) => onToggle(item),
                      ),
                      Expanded(
                        child: Text(
                          item.label,
                          style: textTheme.bodyLarge?.copyWith(
                            color: item.packed
                                ? colors.textSecondary
                                : colors.textPrimary,
                            fontWeight: FontWeight.w600,
                            decoration: item.packed
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Quitar',
                        onPressed: () => onDelete(item),
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
