import 'package:material_ui/material_ui.dart';

import '../../core/database/database_scope.dart';
import '../../core/database/pocket_database.dart';
import '../../core/theme/pocket_colors.dart';
import '../../core/widgets/empty_message.dart';
import 'trip_detail_screen.dart';
import 'trip_form_screen.dart';
import 'trip_repository.dart';
import 'trip_widgets.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  TripRepository? _repository;
  Stream<List<TripSummary>>? _trips;
  bool _showPast = false;

  TripRepository get _repo => _repository!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_repository == null) {
      _repository = TripRepository(DatabaseScope.of(context));
      _trips = _repo.watchTrips();
    }
  }

  Future<void> _add() async {
    final trip = await Navigator.of(context).push<Trip>(
      MaterialPageRoute(builder: (_) => TripFormScreen(repository: _repo)),
    );
    if (trip == null || !mounted) return;
    _open(trip);
  }

  void _open(Trip trip) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripDetailScreen(repository: _repo, tripId: trip.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return StreamBuilder<List<TripSummary>>(
      stream: _trips,
      builder: (context, snapshot) {
        final trips = snapshot.data;
        final hasAny = trips != null && trips.isNotEmpty;

        Widget section(String title, {Widget? trailing}) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        );

        Widget body() {
          if (snapshot.hasError) {
            return const Center(
              child: EmptyMessage(
                icon: Icons.error_outline_rounded,
                title: 'No se pudieron cargar tus viajes',
                body: 'Cierra y vuelve a abrir esta pantalla.',
              ),
            );
          }
          if (trips == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!hasAny) {
            return Center(
              child: SingleChildScrollView(
                child: EmptyMessage(
                  icon: Icons.flight_takeoff_rounded,
                  title: '¿A dónde vas a ir?',
                  body:
                      'Guarda tus próximos viajes con su cuenta regresiva, '
                      'vuelos, hospedaje, reservaciones y la lista de lo que '
                      'tienes que empacar.',
                  action: 'Agregar viaje',
                  onAction: _add,
                ),
              ),
            );
          }
          final active = [
            for (final s in trips)
              if (!TripStatus.of(s.trip).isPast) s,
          ];
          final past = [
            for (final s in trips.reversed)
              if (TripStatus.of(s.trip).isPast) s,
          ];
          final next = active.isEmpty ? null : active.first;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              96 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              if (next != null)
                TripHero(
                  trip: next.trip,
                  plans: next.plans,
                  packed: next.packed,
                  packing: next.packing,
                  onTap: () => _open(next.trip),
                )
              else
                EmptyMessage(
                  icon: Icons.luggage_rounded,
                  title: 'Sin viajes próximos',
                  body: 'Agrega el siguiente cuando lo tengas en mente.',
                  action: 'Agregar viaje',
                  onAction: _add,
                ),
              if (active.length > 1) ...[
                section('Después'),
                for (final summary in active.skip(1))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TripTile(
                      summary: summary,
                      onTap: () => _open(summary.trip),
                    ),
                  ),
              ],
              if (past.isNotEmpty) ...[
                section(
                  'Viajes pasados (${past.length})',
                  trailing: TextButton(
                    onPressed: () => setState(() => _showPast = !_showPast),
                    child: Text(_showPast ? 'Ocultar' : 'Ver'),
                  ),
                ),
                if (_showPast)
                  for (final summary in past)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TripTile(
                        summary: summary,
                        onTap: () => _open(summary.trip),
                      ),
                    ),
              ],
            ],
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Próximos viajes')),
          floatingActionButton: hasAny
              ? FloatingActionButton.extended(
                  onPressed: _add,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Viaje'),
                )
              : null,
          body: body(),
        );
      },
    );
  }
}
