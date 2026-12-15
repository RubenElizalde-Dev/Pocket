import 'package:material_ui/material_ui.dart';

enum ReminderKind {
  birthday(
    'Cumpleaños',
    Icons.cake_rounded,
    Color(0xFFFF5D8F),
    'Cumpleaños de…',
  ),
  anniversary(
    'Aniversario',
    Icons.favorite_rounded,
    Color(0xFFE5484D),
    'Aniversario con…',
  ),
  payment('Pago', Icons.payments_rounded, Color(0xFF22B893), 'Pagar la luz…'),
  health(
    'Salud',
    Icons.medication_rounded,
    Color(0xFF3BA7FF),
    'Cita con el dentista…',
  ),
  task('Pendiente', Icons.task_alt_rounded, Color(0xFFFF8A3D), 'Llamar a…'),
  document(
    'Documento',
    Icons.badge_rounded,
    Color(0xFF1E86E0),
    'Vence mi pasaporte…',
  ),
  other(
    'Otro',
    Icons.notifications_rounded,
    Color(0xFF8B6CFF),
    '¿Qué te recuerdo?',
  );

  const ReminderKind(this.label, this.icon, this.color, this.hint);

  final String label;
  final IconData icon;
  final Color color;
  final String hint;

  ReminderRepeat get defaultRepeat => switch (this) {
    birthday || anniversary => ReminderRepeat.yearly,
    payment => ReminderRepeat.monthly,
    _ => ReminderRepeat.none,
  };

  List<int> get defaultAdvance => switch (this) {
    birthday || anniversary => const [0, 1],
    payment => const [0, 3],
    document => const [0, 30, 60],
    _ => const [0],
  };

  bool get countsYears => this == birthday || this == anniversary;

  bool get userCreated => this != document;
}

enum ReminderRepeat {
  none('Una vez'),
  daily('Diario'),
  weekly('Cada semana'),
  monthly('Cada mes'),
  yearly('Cada año');

  const ReminderRepeat(this.label);

  final String label;
}

const advanceOptions = [0, 1, 3, 7];

String advanceLabel(int days) => switch (days) {
  0 => 'El mismo día',
  1 => '1 día antes',
  7 => '1 semana antes',
  _ => '$days días antes',
};
