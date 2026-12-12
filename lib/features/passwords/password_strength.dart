import 'dart:math';

enum PasswordStrength { weak, fair, good, strong }

abstract final class PasswordStrengthMeter {
  static const _common = {
    '123456',
    '1234567',
    '12345678',
    '123456789',
    '1234567890',
    '111111',
    '000000',
    '123123',
    '654321',
    'password',
    'password1',
    'contraseña',
    'contrasena',
    'qwerty',
    'qwerty123',
    'abc123',
    'iloveyou',
    'teamo',
    'admin',
    'welcome',
    'letmein',
    'dragon',
    'monkey',
    'football',
    'futbol',
    'mexico',
    'hola123',
  };

  static const _sequences = [
    'abcdefghijklmnopqrstuvwxyz',
    '01234567890',
    'qwertyuiop',
    'asdfghjkl',
    'zxcvbnm',
  ];

  static PasswordStrength evaluate(String password) {
    if (password.length < 8) return PasswordStrength.weak;
    final lower = password.toLowerCase();
    if (_common.contains(lower)) return PasswordStrength.weak;
    if (password.split('').toSet().length <= 2) return PasswordStrength.weak;

    var pool = 0;
    if (RegExp('[a-z]').hasMatch(password)) pool += 26;
    if (RegExp('[A-Z]').hasMatch(password)) pool += 26;
    if (RegExp('[0-9]').hasMatch(password)) pool += 10;
    if (RegExp('[^a-zA-Z0-9]').hasMatch(password)) pool += 33;

    var bits = password.length * log(pool) / ln2;
    if (_hasSequence(lower)) bits -= 15;
    if (RegExp(r'(.)\1\1').hasMatch(password)) bits -= 10;
    for (final word in _common) {
      if (word.length >= 5 && lower.contains(word)) {
        bits -= 20;
        break;
      }
    }

    if (bits < 45) return PasswordStrength.weak;
    if (bits < 60) return PasswordStrength.fair;
    if (bits < 80) return PasswordStrength.good;
    return PasswordStrength.strong;
  }

  static bool _hasSequence(String lower) {
    for (final sequence in _sequences) {
      for (var i = 0; i + 4 <= sequence.length; i++) {
        if (lower.contains(sequence.substring(i, i + 4))) return true;
      }
    }
    return false;
  }
}
