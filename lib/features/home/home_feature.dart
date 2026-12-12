import 'package:material_ui/material_ui.dart';

class HomeFeature {
  const HomeFeature({
    required this.icon,
    required this.title,
    required this.description,
    required this.builder,
    this.useAltColor = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final WidgetBuilder builder;
  final bool useAltColor;
}
