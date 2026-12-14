import 'package:material_ui/material_ui.dart';

enum CardKind {
  credit('Crédito', Icons.credit_card_rounded),
  debit('Débito', Icons.account_balance_wallet_rounded);

  const CardKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum CardColor {
  orange(Color(0xFFFF8A3D), Color(0xFFD9621A)),
  sky(Color(0xFF3BA7FF), Color(0xFF1666B8)),
  green(Color(0xFF22B893), Color(0xFF0E7F64)),
  purple(Color(0xFF8B6CFF), Color(0xFF5A3FD1)),
  pink(Color(0xFFFF5D8F), Color(0xFFC92F63)),
  gold(Color(0xFFE9B43A), Color(0xFFA9781A)),
  graphite(Color(0xFF4A5A6E), Color(0xFF1D2A3A)),
  black(Color(0xFF2B2B33), Color(0xFF0B0B0F));

  const CardColor(this.color, this.deep);

  final Color color;
  final Color deep;
}
