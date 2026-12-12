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

String formatDateTime(DateTime value) {
  final local = value.toLocal();
  final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'a.\u00a0m.' : 'p.\u00a0m.';
  return '${local.day} ${_months[local.month - 1]} ${local.year}, '
      '$hour12:$minute\u00a0$period';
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
