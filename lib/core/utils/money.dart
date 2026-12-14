String formatMoney(int cents, {bool showCents = true}) {
  final negative = cents < 0;
  final abs = cents.abs();
  final whole = (abs ~/ 100).toString();
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.write(whole[i]);
  }
  final decimals = (abs % 100).toString().padLeft(2, '0');
  final tail = showCents ? '.$decimals' : '';
  return '${negative ? '-' : ''}\$$buffer$tail';
}

int? parseMoney(String input) {
  final text = input.trim().replaceAll(RegExp(r'[\s$,]'), '');
  if (text.isEmpty) return null;
  final match = RegExp(r'^(\d+)(?:\.(\d{0,2}))?$').firstMatch(text);
  if (match == null) return null;
  final whole = int.parse(match.group(1)!);
  final decimals = (match.group(2) ?? '').padRight(2, '0');
  final cents = whole * 100 + int.parse(decimals);
  return cents;
}

String centsToInput(int cents) {
  final whole = cents ~/ 100;
  final rest = cents % 100;
  return rest == 0 ? '$whole' : '$whole.${rest.toString().padLeft(2, '0')}';
}
