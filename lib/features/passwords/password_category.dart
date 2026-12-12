import 'package:material_ui/material_ui.dart';

enum PasswordCategory {
  banking('Bancos', Icons.account_balance_rounded),
  social('Redes sociales', Icons.forum_rounded),
  email('Correo', Icons.mail_rounded),
  shopping('Compras', Icons.shopping_bag_rounded),
  entertainment('Streaming y juegos', Icons.sports_esports_rounded),
  work('Trabajo', Icons.work_rounded),
  school('Estudios', Icons.school_rounded),
  services('Servicios', Icons.bolt_rounded),
  health('Salud', Icons.favorite_rounded);

  const PasswordCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static const _keywords = <PasswordCategory, List<String>>{
    PasswordCategory.banking: [
      'banco',
      'bank',
      'bbva',
      'santander',
      'banorte',
      'banamex',
      'citi',
      'hsbc',
      'azteca',
      'scotiabank',
      'inbursa',
      'nu',
      'paypal',
      'mercadopago',
      'stori',
      'klar',
      'spin',
      'amex',
      'visa',
      'mastercard',
      'binance',
      'bitso',
      'sat',
      'afore',
    ],
    PasswordCategory.social: [
      'facebook',
      'instagram',
      'twitter',
      'tiktok',
      'snapchat',
      'whatsapp',
      'telegram',
      'linkedin',
      'reddit',
      'pinterest',
      'threads',
      'discord',
      'signal',
      'messenger',
      'bluesky',
    ],
    PasswordCategory.email: [
      'gmail',
      'outlook',
      'hotmail',
      'yahoo',
      'icloud',
      'proton',
      'correo',
      'mail',
      'live',
    ],
    PasswordCategory.shopping: [
      'amazon',
      'mercadolibre',
      'liverpool',
      'walmart',
      'coppel',
      'shein',
      'temu',
      'aliexpress',
      'ebay',
      'costco',
      'sams',
      'oxxo',
      'rappi',
      'uber',
      'didi',
      'ubereats',
    ],
    PasswordCategory.entertainment: [
      'netflix',
      'spotify',
      'disney',
      'hbo',
      'max',
      'prime',
      'youtube',
      'twitch',
      'steam',
      'xbox',
      'playstation',
      'psn',
      'nintendo',
      'epic',
      'parsec',
      'crunchyroll',
      'vix',
      'appletv',
      'deezer',
      'roblox',
      'riot',
    ],
    PasswordCategory.work: [
      'slack',
      'teams',
      'zoom',
      'jira',
      'github',
      'gitlab',
      'notion',
      'trello',
      'asana',
      'trabajo',
      'office',
      'microsoft',
      'aws',
      'azure',
      'figma',
    ],
    PasswordCategory.school: [
      'escuela',
      'universidad',
      'unam',
      'ipn',
      'tec',
      'classroom',
      'moodle',
      'coursera',
      'udemy',
      'platzi',
      'duolingo',
      'canvas',
    ],
    PasswordCategory.services: [
      'cfe',
      'telmex',
      'izzi',
      'totalplay',
      'megacable',
      'telcel',
      'att',
      'movistar',
      'luz',
      'agua',
      'gas',
      'internet',
      'wifi',
      'router',
    ],
    PasswordCategory.health: [
      'imss',
      'issste',
      'salud',
      'hospital',
      'doctor',
      'farmacia',
      'seguro',
      'gnp',
      'axa',
      'metlife',
    ],
  };

  static PasswordCategory? suggest(String title, String website) {
    final text = '$title $website'.toLowerCase();
    final words = text
        .split(RegExp(r'[^a-z0-9áéíóúñ]+'))
        .where((w) => w.isNotEmpty)
        .toSet();
    final joined = text.replaceAll(RegExp(r'[^a-z0-9]'), '');
    for (final entry in _keywords.entries) {
      for (final keyword in entry.value) {
        if (words.contains(keyword) ||
            (keyword.length >= 5 && joined.contains(keyword))) {
          return entry.key;
        }
      }
    }
    return null;
  }
}
