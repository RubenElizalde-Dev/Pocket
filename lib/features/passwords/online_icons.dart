import 'package:material_ui/material_ui.dart';

import '../../core/storage/app_preferences.dart';

Future<bool> askToEnableOnlineIcons(BuildContext context) async {
  final preferences = PreferencesScope.of(context);
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.image_search_rounded, size: 36),
      title: const Text('¿Buscar íconos en internet?'),
      content: const Text(
        'Para encontrar el ícono de la app o del sitio, Pocket enviará solo '
        'el nombre o la página (por ejemplo "Netflix" o "netflix.com") a la '
        'tienda de apps, Google, DuckDuckGo o al propio sitio.\n\n'
        'Tus usuarios, contraseñas y notas nunca salen de tu celular. El '
        'ícono se guarda cifrado y solo se descarga una vez.\n\n'
        'Puedes desactivarlo cuando quieras.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Ahora no'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Activar'),
        ),
      ],
    ),
  );
  if (accepted != true) return false;
  await preferences.setOnlineIcons(true);
  return true;
}
