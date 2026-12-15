const _months = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

const _weekdays = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];

String formatTime(DateTime value) {
  final local = value.toLocal();
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'a.\u00a0m.' : 'p.\u00a0m.';
  return '$hour12:$minute\u00a0$period';
}

String formatDateTime(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_months[local.month - 1]} ${local.year}, '
      '${formatTime(local)}';
}

const _monthsLong = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

const _weekdaysLong = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

String formatLongDate(DateTime value) {
  final local = value.toLocal();
  return '${_weekdaysLong[local.weekday - 1]} ${local.day} de '
      '${_monthsLong[local.month - 1]}';
}

String formatFullDate(DateTime value) =>
    '${formatLongDate(value)} de ${value.toLocal().year}';

String formatDayMonth(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_months[local.month - 1]}';
}

String formatWeekdayDate(DateTime value) {
  final local = value.toLocal();
  return '${_weekdays[local.weekday - 1]} ${local.day} '
      '${_months[local.month - 1]}';
}

String formatDateRange(DateTime start, DateTime end) {
  final a = start.toLocal();
  final b = end.toLocal();
  if (a.year == b.year && a.month == b.month) {
    if (a.day == b.day) return formatDate(a);
    return '${a.day} al ${b.day} ${_months[b.month - 1]} ${b.year}';
  }
  if (a.year == b.year) {
    return '${a.day} ${_months[a.month - 1]} al ${b.day} '
        '${_months[b.month - 1]} ${b.year}';
  }
  return '${formatDate(a)} al ${formatDate(b)}';
}

String formatDate(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_months[local.month - 1]} ${local.year}';
}

String formatRelative(DateTime value, [DateTime? now]) {
  final local = value.toLocal();
  final current = (now ?? DateTime.now()).toLocal();
  final diff = current.difference(local);
  if (diff.inMinutes < 1) return 'hace un momento';
  if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'hace ${diff.inHours} h';
  final days = DateTime(
    current.year,
    current.month,
    current.day,
  ).difference(DateTime(local.year, local.month, local.day)).inDays;
  if (days == 1) return 'ayer';
  if (days < 7) return 'hace $days días';
  return formatDate(local);
}
