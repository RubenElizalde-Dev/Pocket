import 'package:material_ui/material_ui.dart';

import 'theme_controller.dart';

class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  static const _options = [
    (ThemeMode.system, 'Automático', Icons.brightness_auto_outlined),
    (ThemeMode.light, 'Claro', Icons.light_mode_outlined),
    (ThemeMode.dark, 'Oscuro', Icons.dark_mode_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);
    final current = controller.value;
    final currentIcon = _options.firstWhere((o) => o.$1 == current).$3;

    return PopupMenuButton<ThemeMode>(
      tooltip: 'Tema',
      icon: Icon(currentIcon),
      initialValue: current,
      onSelected: controller.setMode,
      itemBuilder: (context) => [
        for (final (mode, label, icon) in _options)
          CheckedPopupMenuItem<ThemeMode>(
            value: mode,
            checked: mode == current,
            child: Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 12),
                Text(label),
              ],
            ),
          ),
      ],
    );
  }
}
