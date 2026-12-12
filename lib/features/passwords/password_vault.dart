import 'package:material_ui/material_ui.dart';

enum PasswordVault {
  personal(
    title: 'Contraseñas personales',
    shortTitle: 'Personales',
    description: 'Tus cuentas, cifradas solo en tu celular.',
    emptyText:
        'Guarda aquí las contraseñas de tus cuentas personales. '
        'Se quedan cifradas solo en tu celular.',
    icon: Icons.key_rounded,
  ),
  work(
    title: 'Contraseñas de trabajo',
    shortTitle: 'Trabajo',
    description: 'Accesos del trabajo, separados y cifrados.',
    emptyText:
        'Guarda aquí los accesos del trabajo: correo, VPN, sistemas y '
        'servidores. Van separados de los personales y cifrados solo en tu '
        'celular.',
    icon: Icons.work_rounded,
  );

  const PasswordVault({
    required this.title,
    required this.shortTitle,
    required this.description,
    required this.emptyText,
    required this.icon,
  });

  final String title;
  final String shortTitle;
  final String description;
  final String emptyText;
  final IconData icon;
}
