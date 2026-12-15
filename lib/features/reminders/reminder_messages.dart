import '../../core/utils/date_format.dart';
import 'reminder_repository.dart';
import 'reminder_style.dart';

class ReminderMessage {
  const ReminderMessage(this.title, this.body);

  final String title;
  final String body;
}

String _subject(String title, List<String> prefixes) {
  final lower = title.toLowerCase();
  for (final prefix in prefixes) {
    if (lower.startsWith(prefix) && title.length > prefix.length) {
      return title.substring(prefix.length).trim();
    }
  }
  return title.trim();
}

String _capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

String _when(int days) => switch (days) {
  0 => 'Hoy',
  1 => 'Mañana',
  2 => 'Pasado mañana',
  7 => 'En una semana',
  _ => 'En $days días',
};

ReminderMessage reminderMessage(ReminderAlert alert) {
  final reminder = alert.reminder;
  final title = reminder.title.trim();
  final occurrence = alert.occurrence;
  final days = alert.daysBefore;
  final when = _when(days);
  final date = _capitalize(formatLongDate(occurrence));
  final time = formatTime(occurrence);
  final years = ReminderSchedule.yearsAt(reminder, occurrence);

  switch (reminder.kind) {
    case ReminderKind.birthday:
      final name = _subject(title, const [
        'cumpleaños de ',
        'cumpleaños ',
        'cumple de ',
        'cumple ',
      ]);
      final age = years == null
          ? null
          : 'cumple $years ${years == 1 ? 'año' : 'años'}';
      if (days == 0) {
        return ReminderMessage(
          '🎂 Hoy es el cumpleaños de $name',
          [
            if (age != null) '${_capitalize(age)}.',
            '¡Mándale un mensaje o llámale para felicitarle! 🎉',
          ].join(' '),
        );
      }
      return ReminderMessage(
        '🎂 $when es el cumpleaños de $name',
        '$date${age == null ? '' : ' · $age'}. '
            '${days == 1 ? 'Aún tienes tiempo de preparar un detalle.' : 'Buen momento para pensar en un regalo.'}',
      );
    case ReminderKind.anniversary:
      final together = years == null
          ? null
          : 'cumplen $years ${years == 1 ? 'año' : 'años'}';
      if (days == 0) {
        return ReminderMessage(
          '💞 Hoy: $title',
          [
            if (together != null) '${_capitalize(together)}.',
            '¡Felicidades! Disfruten el día. 🥂',
          ].join(' '),
        );
      }
      return ReminderMessage(
        '💞 $when: $title',
        '$date${together == null ? '' : ' · $together'}. '
            'Planea algo especial.',
      );
    case ReminderKind.payment when reminder.cardId != null:
      if (days == 0) {
        return ReminderMessage(
          '💳 Hoy es el día de pago: $title',
          'Paga hoy para no generar intereses. Lo ideal es pagar el total; '
              'como mínimo, el pago mínimo.',
        );
      }
      return ReminderMessage(
        '💳 ${days == 1 ? 'Mañana' : when} es el día de pago: $title',
        'Págala antes del ${formatLongDate(occurrence)} para no generar '
            'intereses. Revisa en Pocket cuánto llevas gastado.',
      );
    case ReminderKind.payment:
      if (days == 0) {
        return ReminderMessage(
          '💸 Hoy vence: $title',
          'Que no se te pase: haz el pago hoy para evitar recargos.',
        );
      }
      return ReminderMessage(
        '💸 $when vence: $title',
        'Vence el ${formatLongDate(occurrence)}. Ve preparando el pago.',
      );
    case ReminderKind.health:
      if (days == 0) {
        return ReminderMessage(
          '🩺 Es hora: $title',
          'Hoy a las $time. Cuida tu salud. 💙',
        );
      }
      return ReminderMessage('🩺 $when: $title', '$date a las $time.');
    case ReminderKind.task:
      if (days == 0) {
        return ReminderMessage(
          '✅ Pendiente para hoy: $title',
          'Cuando lo termines, márcalo como hecho en Pocket.',
        );
      }
      return ReminderMessage(
        '✅ $when: $title',
        'Es para el ${formatLongDate(occurrence)} a las $time.',
      );
    case ReminderKind.document:
      if (days == 0) {
        return ReminderMessage(
          '🪪 Hoy vence: $title',
          'Desde mañana ya no será válido. Renuévalo lo antes posible.',
        );
      }
      return ReminderMessage(
        switch (days) {
          1 => '🪪 Mañana vence: $title',
          7 => '🪪 Vence en una semana: $title',
          _ => '🪪 Vence en $days días: $title',
        },
        'Vence el ${formatLongDate(occurrence)}. '
        '${days >= 30 ? 'Empieza el trámite con tiempo: las citas pueden tardar.' : 'Si aún no lo renuevas, hazlo pronto.'}',
      );
    case ReminderKind.other:
      if (days == 0) {
        return ReminderMessage('🔔 Es hora: $title', 'Hoy a las $time.');
      }
      return ReminderMessage('🔔 $when: $title', '$date a las $time.');
  }
}
