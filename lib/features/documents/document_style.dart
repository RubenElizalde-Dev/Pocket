import 'package:material_ui/material_ui.dart';

enum DocumentKind {
  ine(
    'INE',
    Icons.badge_rounded,
    Color(0xFFE5484D),
    'Clave de elector',
    expires: true,
  ),
  passport(
    'Pasaporte',
    Icons.menu_book_rounded,
    Color(0xFF1E86E0),
    'Número de pasaporte',
    expires: true,
  ),
  license(
    'Licencia de manejo',
    Icons.directions_car_rounded,
    Color(0xFFFF8A3D),
    'Número de licencia',
    expires: true,
  ),
  curp('CURP', Icons.fingerprint_rounded, Color(0xFF22B893), 'CURP'),
  nss('NSS', Icons.health_and_safety_rounded, Color(0xFF0E7F64), 'NSS'),
  rfc('RFC', Icons.receipt_long_rounded, Color(0xFF8B6CFF), 'RFC'),
  insurance(
    'Póliza de seguro',
    Icons.shield_rounded,
    Color(0xFF5A3FD1),
    'Número de póliza',
    expires: true,
  ),
  vehicle(
    'Tarjeta de circulación',
    Icons.directions_car_filled_rounded,
    Color(0xFFF2A930),
    'Placas',
    expires: true,
  ),
  birth(
    'Acta de nacimiento',
    Icons.child_care_rounded,
    Color(0xFFFF5D8F),
    'Número de acta',
  ),
  other(
    'Otro documento',
    Icons.description_rounded,
    Color(0xFF4A5A6E),
    'Número o folio',
  );

  const DocumentKind(
    this.label,
    this.icon,
    this.color,
    this.numberLabel, {
    this.expires = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String numberLabel;
  final bool expires;

  bool get uppercaseNumber =>
      this == ine || this == curp || this == rfc || this == vehicle;
}

const documentAdvanceOptions = [0, 7, 30, 60, 90];

const defaultDocumentAdvance = [0, 30, 60];

const maxDocumentPhotos = 4;
