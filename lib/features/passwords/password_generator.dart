import 'dart:convert';
import 'dart:math';

import 'passphrase_words.dart';

enum GeneratorMode { random, passphrase }

class GeneratorOptions {
  const GeneratorOptions({
    this.mode = GeneratorMode.random,
    this.length = 16,
    this.uppercase = true,
    this.digits = true,
    this.symbols = true,
    this.words = 4,
    this.separator = '-',
    this.capitalize = true,
    this.addNumber = true,
  });

  factory GeneratorOptions.fromJson(String? raw) {
    if (raw == null || raw.isEmpty) return const GeneratorOptions();
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      const d = GeneratorOptions();
      return GeneratorOptions(
        mode: GeneratorMode.values.firstWhere(
          (m) => m.name == json['mode'],
          orElse: () => d.mode,
        ),
        length: ((json['length'] as int?) ?? d.length).clamp(
          minLength,
          maxLength,
        ),
        uppercase: json['uppercase'] as bool? ?? d.uppercase,
        digits: json['digits'] as bool? ?? d.digits,
        symbols: json['symbols'] as bool? ?? d.symbols,
        words: ((json['words'] as int?) ?? d.words).clamp(minWords, maxWords),
        separator: separators.contains(json['separator'])
            ? json['separator'] as String
            : d.separator,
        capitalize: json['capitalize'] as bool? ?? d.capitalize,
        addNumber: json['addNumber'] as bool? ?? d.addNumber,
      );
    } catch (_) {
      return const GeneratorOptions();
    }
  }

  static const minLength = 8;
  static const maxLength = 64;
  static const minWords = 3;
  static const maxWords = 8;
  static const separators = ['-', '.', '_', ' '];

  final GeneratorMode mode;
  final int length;
  final bool uppercase;
  final bool digits;
  final bool symbols;
  final int words;
  final String separator;
  final bool capitalize;
  final bool addNumber;

  GeneratorOptions copyWith({
    GeneratorMode? mode,
    int? length,
    bool? uppercase,
    bool? digits,
    bool? symbols,
    int? words,
    String? separator,
    bool? capitalize,
    bool? addNumber,
  }) {
    return GeneratorOptions(
      mode: mode ?? this.mode,
      length: length ?? this.length,
      uppercase: uppercase ?? this.uppercase,
      digits: digits ?? this.digits,
      symbols: symbols ?? this.symbols,
      words: words ?? this.words,
      separator: separator ?? this.separator,
      capitalize: capitalize ?? this.capitalize,
      addNumber: addNumber ?? this.addNumber,
    );
  }

  String toJson() => jsonEncode({
    'mode': mode.name,
    'length': length,
    'uppercase': uppercase,
    'digits': digits,
    'symbols': symbols,
    'words': words,
    'separator': separator,
    'capitalize': capitalize,
    'addNumber': addNumber,
  });

  String generate() => switch (mode) {
    GeneratorMode.random => PasswordGenerator.generate(
      length: length,
      uppercase: uppercase,
      digits: digits,
      symbols: symbols,
    ),
    GeneratorMode.passphrase => PasswordGenerator.passphrase(
      words: words,
      separator: separator,
      capitalize: capitalize,
      addNumber: addNumber,
    ),
  };
}

abstract final class PasswordGenerator {
  static const _lower = 'abcdefghijkmnopqrstuvwxyz';
  static const _upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  static const _digits = '23456789';
  static const _symbols = '!@#\$%&*?-_+=';

  static String generate({
    int length = 16,
    bool uppercase = true,
    bool digits = true,
    bool symbols = true,
  }) {
    final random = Random.secure();
    String pick(String chars) => chars[random.nextInt(chars.length)];

    final groups = [
      _lower,
      if (uppercase) _upper,
      if (digits) _digits,
      if (symbols) _symbols,
    ];
    final all = groups.join();
    final size = max(length, groups.length);
    final chars = [
      for (final group in groups) pick(group),
      for (var i = groups.length; i < size; i++) pick(all),
    ]..shuffle(random);
    return chars.join();
  }

  static String passphrase({
    int words = 4,
    String separator = '-',
    bool capitalize = true,
    bool addNumber = true,
  }) {
    final random = Random.secure();
    final list = PassphraseWords.all;
    final parts = [
      for (var i = 0; i < words; i++)
        _styled(list[random.nextInt(list.length)], capitalize),
      if (addNumber) '${10 + random.nextInt(90)}',
    ];
    return parts.join(separator);
  }

  static String _styled(String word, bool capitalize) =>
      capitalize ? word[0].toUpperCase() + word.substring(1) : word;
}
