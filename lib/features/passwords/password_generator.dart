import 'dart:math';

abstract final class PasswordGenerator {
  static const _lower = 'abcdefghijkmnopqrstuvwxyz';
  static const _upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  static const _digits = '23456789';
  static const _symbols = '!@#\$%&*?-_+=';

  static String generate({int length = 16}) {
    final random = Random.secure();
    String pick(String chars) => chars[random.nextInt(chars.length)];

    final all = _lower + _upper + _digits + _symbols;
    final chars = [
      pick(_lower),
      pick(_upper),
      pick(_digits),
      pick(_symbols),
      for (var i = 4; i < length; i++) pick(all),
    ]..shuffle(random);
    return chars.join();
  }
}
