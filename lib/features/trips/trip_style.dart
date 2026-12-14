import 'package:material_ui/material_ui.dart';

enum TripKind {
  beach(
    'Playa',
    Icons.beach_access_rounded,
    Color(0xFF22B8C9),
    Color(0xFF0E7F9C),
  ),
  city(
    'Ciudad',
    Icons.location_city_rounded,
    Color(0xFF8B6CFF),
    Color(0xFF5A3FD1),
  ),
  nature(
    'Naturaleza',
    Icons.forest_rounded,
    Color(0xFF22B893),
    Color(0xFF0E7F64),
  ),
  snow('Nieve', Icons.ac_unit_rounded, Color(0xFF5BA8FF), Color(0xFF2F6FCC)),
  road(
    'Carretera',
    Icons.directions_car_rounded,
    Color(0xFFFF8A3D),
    Color(0xFFD9621A),
  ),
  abroad(
    'Extranjero',
    Icons.public_rounded,
    Color(0xFFFF5D8F),
    Color(0xFFC92F63),
  ),
  business(
    'Trabajo',
    Icons.business_center_rounded,
    Color(0xFF4A5A6E),
    Color(0xFF1D2A3A),
  );

  const TripKind(this.label, this.icon, this.color, this.deep);

  final String label;
  final IconData icon;
  final Color color;
  final Color deep;

  List<String> get packing => [
    ..._basePacking,
    ...switch (this) {
      beach => const [
        'Traje de baño',
        'Bloqueador solar',
        'Lentes de sol',
        'Sandalias',
        'Gorra o sombrero',
        'Toalla de playa',
      ],
      city => const ['Tenis cómodos', 'Paraguas', 'Batería portátil'],
      nature => const [
        'Repelente',
        'Botas o tenis de montaña',
        'Lámpara',
        'Botella de agua',
        'Botiquín',
      ],
      snow => const [
        'Chamarra',
        'Guantes',
        'Gorro',
        'Bufanda',
        'Ropa térmica',
        'Crema para labios',
      ],
      road => const [
        'Licencia de manejo',
        'Tarjeta de circulación',
        'Seguro del auto',
        'Efectivo para casetas',
        'Botanas',
      ],
      abroad => const [
        'Pasaporte',
        'Visa',
        'Adaptador de enchufe',
        'Seguro de viaje',
        'Moneda local',
        'Avisar al banco del viaje',
      ],
      business => const [
        'Laptop y cargador',
        'Ropa formal',
        'Tarjetas de presentación',
        'Documentos de la junta',
      ],
    },
  ];

  static const _basePacking = [
    'INE o identificación',
    'Cargador del celular',
    'Ropa para cada día',
    'Pijama',
    'Cepillo y pasta de dientes',
    'Medicinas',
  ];
}

enum PlanKind {
  flight('Vuelo', Icons.flight_takeoff_rounded, Color(0xFF3BA7FF)),
  lodging('Hospedaje', Icons.hotel_rounded, Color(0xFF8B6CFF)),
  transport('Transporte', Icons.directions_bus_rounded, Color(0xFF22B893)),
  car('Auto', Icons.directions_car_rounded, Color(0xFFFF8A3D)),
  activity('Actividad', Icons.local_activity_rounded, Color(0xFFFF5D8F)),
  food('Comida', Icons.restaurant_rounded, Color(0xFFF2A930)),
  other('Otro', Icons.push_pin_rounded, Color(0xFF8A96A8));

  const PlanKind(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  String get titleHint => switch (this) {
    flight => 'Vuelo a Cancún · AM 524',
    lodging => 'Hotel Riu, Airbnb…',
    transport => 'Autobús ADO, tren, ferry…',
    car => 'Renta de auto',
    activity => 'Tour, museo, concierto…',
    food => 'Reservación en restaurante',
    other => '¿Qué vas a hacer?',
  };
}
