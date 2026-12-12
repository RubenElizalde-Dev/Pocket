import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/pocket_colors.dart';
import 'password_strength.dart';

extension PasswordStrengthStyle on PasswordStrength {
  String get label => switch (this) {
    PasswordStrength.weak => 'Débil',
    PasswordStrength.fair => 'Regular',
    PasswordStrength.good => 'Buena',
    PasswordStrength.strong => 'Fuerte',
  };

  Color get color => switch (this) {
    PasswordStrength.weak => Colors.red.shade400,
    PasswordStrength.fair => AppColors.orange,
    PasswordStrength.good => AppColors.sky,
    PasswordStrength.strong => Colors.green.shade500,
  };
}

class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strength = PasswordStrengthMeter.evaluate(password);
    final level = strength.index + 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
      child: Row(
        children: [
          Expanded(
            child: Row(
              spacing: 6,
              children: [
                for (var i = 1; i <= PasswordStrength.values.length; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 6,
                      decoration: BoxDecoration(
                        color: i <= level ? strength.color : colors.tile,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 64,
            child: Text(
              strength.label,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: strength.color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
