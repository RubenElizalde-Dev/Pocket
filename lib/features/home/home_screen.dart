import 'package:material_ui/material_ui.dart';

import '../../core/theme/pocket_colors.dart';
import '../../core/theme/theme_mode_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pocket'),
        actions: const [ThemeModeButton()],
      ),
      body: Center(
        child: Text(
          'Inicio',
          style: TextStyle(color: context.colors.textSecondary),
        ),
      ),
    );
  }
}
