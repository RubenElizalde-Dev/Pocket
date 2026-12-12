import 'package:material_ui/material_ui.dart';

import '../../core/storage/app_preferences.dart';
import '../../core/theme/pocket_colors.dart';
import 'password_generator.dart';
import 'password_strength_bar.dart';

Future<String?> showPasswordGenerator(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colors.background,
    builder: (_) => const _GeneratorSheet(),
  );
}

class _GeneratorSheet extends StatefulWidget {
  const _GeneratorSheet();

  @override
  State<_GeneratorSheet> createState() => _GeneratorSheetState();
}

class _GeneratorSheetState extends State<_GeneratorSheet> {
  late final AppPreferences _preferences = PreferencesScope.of(context);
  late GeneratorOptions _options = GeneratorOptions.fromJson(
    _preferences.generatorOptions,
  );
  late String _password = _options.generate();

  void _update(GeneratorOptions options) {
    setState(() {
      _options = options;
      _password = options.generate();
    });
    _preferences.setGeneratorOptions(options.toJson());
  }

  void _regenerate() => setState(() => _password = _options.generate());

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final random = _options.mode == GeneratorMode.random;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Generar contraseña',
              style: textTheme.titleLarge?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      _password,
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: random ? 1.2 : 0.3,
                        height: 1.35,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Generar otra',
                    icon: Icon(Icons.refresh_rounded, color: colors.accent),
                    onPressed: _regenerate,
                  ),
                ],
              ),
            ),
            PasswordStrengthBar(password: _password),
            const SizedBox(height: 20),
            SegmentedButton<GeneratorMode>(
              segments: const [
                ButtonSegment(
                  value: GeneratorMode.random,
                  icon: Icon(Icons.shuffle_rounded),
                  label: Text('Aleatoria'),
                ),
                ButtonSegment(
                  value: GeneratorMode.passphrase,
                  icon: Icon(Icons.text_fields_rounded),
                  label: Text('Frase'),
                ),
              ],
              selected: {_options.mode},
              showSelectedIcon: false,
              onSelectionChanged: (s) =>
                  _update(_options.copyWith(mode: s.first)),
            ),
            const SizedBox(height: 8),
            if (random) ..._randomControls(colors) else ..._phraseControls(),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(_password),
              icon: const Icon(Icons.check_rounded),
              label: const Text('Usar esta contraseña'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _randomControls(PocketColors colors) => [
    _SliderRow(
      label: 'Longitud',
      value: _options.length,
      min: GeneratorOptions.minLength,
      max: GeneratorOptions.maxLength,
      onChanged: (v) => _update(_options.copyWith(length: v)),
    ),
    _Toggle(
      label: 'Mayúsculas',
      example: 'A-Z',
      value: _options.uppercase,
      onChanged: (v) => _update(_options.copyWith(uppercase: v)),
    ),
    _Toggle(
      label: 'Números',
      example: '0-9',
      value: _options.digits,
      onChanged: (v) => _update(_options.copyWith(digits: v)),
    ),
    _Toggle(
      label: 'Símbolos',
      example: '!@#\$%',
      value: _options.symbols,
      onChanged: (v) => _update(_options.copyWith(symbols: v)),
    ),
  ];

  List<Widget> _phraseControls() => [
    _SliderRow(
      label: 'Palabras',
      value: _options.words,
      min: GeneratorOptions.minWords,
      max: GeneratorOptions.maxWords,
      onChanged: (v) => _update(_options.copyWith(words: v)),
    ),
    Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Separador',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: context.colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final s in GeneratorOptions.separators)
                ChoiceChip(
                  label: Text(s == ' ' ? 'Espacio' : s),
                  selected: _options.separator == s,
                  showCheckmark: false,
                  onSelected: (_) => _update(_options.copyWith(separator: s)),
                ),
            ],
          ),
        ],
      ),
    ),
    _Toggle(
      label: 'Mayúscula inicial',
      example: 'Gato',
      value: _options.capitalize,
      onChanged: (v) => _update(_options.copyWith(capitalize: v)),
    ),
    _Toggle(
      label: 'Agregar número',
      example: '42',
      value: _options.addNumber,
      onChanged: (v) => _update(_options.copyWith(addNumber: v)),
    ),
  ];
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: textTheme.bodyLarge?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '$value',
                  style: textTheme.titleMedium?.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            label: '$value',
            onChanged: (v) {
              if (v.round() != value) onChanged(v.round());
            },
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.example,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String example;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      value: value,
      onChanged: onChanged,
      title: Text(
        label,
        style: textTheme.bodyLarge?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        example,
        style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
      ),
    );
  }
}
