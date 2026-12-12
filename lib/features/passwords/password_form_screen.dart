import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/net/icon_finder.dart';
import '../../core/storage/app_preferences.dart';
import '../../core/theme/pocket_colors.dart';
import 'online_icons.dart';
import 'password_category.dart';
import 'password_detail_sheet.dart';
import 'password_entry.dart';
import 'password_generator_sheet.dart';
import 'password_strength_bar.dart';

class PasswordFormScreen extends StatefulWidget {
  const PasswordFormScreen({super.key, this.initial});

  final PasswordEntry? initial;

  @override
  State<PasswordFormScreen> createState() => _PasswordFormScreenState();
}

class _PasswordFormScreenState extends State<PasswordFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _username = TextEditingController(text: widget.initial?.username);
  late final _password = TextEditingController(text: widget.initial?.password);
  late final _website = TextEditingController(text: widget.initial?.website);
  late final _notes = TextEditingController(text: widget.initial?.notes);
  bool _obscure = true;
  late Uint8List? _icon = widget.initial?.icon;
  late PasswordCategory? _category = widget.initial?.category;
  late bool _categoryChosen = widget.initial != null;
  bool _searching = false;
  List<IconCandidate> _candidates = const [];
  bool _notFound = false;
  bool _iconRemoved = false;
  String _lastQuery = '';
  int _searchId = 0;
  Timer? _debounce;
  IconFinder? _finder;
  late final AppPreferences _preferences = PreferencesScope.of(context);

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _lastQuery = _query;
    _title.addListener(_onIdentityChanged);
    _website.addListener(_onIdentityChanged);
  }

  String get _query => '${_title.text.trim()}|${_website.text.trim()}';

  void _onIdentityChanged() {
    setState(() {
      if (!_categoryChosen) {
        _category = PasswordCategory.suggest(_title.text, _website.text);
      }
    });
    if (_query == _lastQuery) return;
    _lastQuery = _query;
    _debounce?.cancel();
    if (!_preferences.onlineIcons.value || _iconRemoved) return;
    _debounce = Timer(const Duration(milliseconds: 900), _searchIcon);
  }

  Future<void> _searchIcon() async {
    _debounce?.cancel();
    final title = _title.text.trim();
    final website = _website.text.trim();
    if (title.isEmpty && website.isEmpty) return;
    final id = ++_searchId;
    setState(() {
      _searching = true;
      _notFound = false;
    });
    final finder = _finder ??= IconFinder();
    final found = await finder.findAll(title: title, website: website);
    if (!mounted || id != _searchId) return;
    final best = IconFinder.pickBest(found);
    setState(() {
      _searching = false;
      _candidates = found;
      if (best != null) {
        _icon = best.bytes;
        _iconRemoved = false;
      } else {
        _notFound = true;
      }
    });
  }

  Future<void> _chooseIcon() async {
    if (!_preferences.onlineIcons.value) {
      await _enableAndSearch();
      return;
    }
    if (_candidates.length < 2) await _searchIcon();
    if (!mounted || _candidates.isEmpty) return;
    final picked = await showModalBottomSheet<Uint8List>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: context.colors.background,
      builder: (_) => _IconChooser(candidates: _candidates, selected: _icon),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _icon = picked;
      _iconRemoved = false;
      _notFound = false;
    });
  }

  Future<void> _enableAndSearch() async {
    if (await askToEnableOnlineIcons(context)) {
      if (!mounted) return;
      setState(() => _iconRemoved = false);
      await _searchIcon();
    }
  }

  void _removeIcon() {
    _searchId++;
    setState(() {
      _icon = null;
      _iconRemoved = true;
      _searching = false;
      _notFound = false;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _finder?.close();
    _title.dispose();
    _username.dispose();
    _password.dispose();
    _website.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final generated = await showPasswordGenerator(context);
    if (generated == null || !mounted) return;
    setState(() {
      _password.text = generated;
      _obscure = false;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final initial = widget.initial;
    final entry = initial == null
        ? PasswordEntry.create(
            title: _title.text.trim(),
            username: _username.text.trim(),
            password: _password.text,
            website: _website.text.trim(),
            notes: _notes.text.trim(),
            icon: _icon,
            category: _category,
          )
        : initial.copyWith(
            title: _title.text.trim(),
            username: _username.text.trim(),
            password: _password.text,
            website: _website.text.trim(),
            notes: _notes.text.trim(),
            icon: _icon,
            clearIcon: _icon == null,
            category: _category,
            clearCategory: _category == null,
          );
    Navigator.of(context).pop(entry);
  }

  String? _required(String? value, String message) =>
      (value == null || value.trim().isEmpty) ? message : null;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar contraseña' : 'Nueva contraseña'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    _IconHeader(
                      title: _title.text,
                      icon: _icon,
                      enabled: _preferences.onlineIcons.value,
                      searching: _searching,
                      notFound: _notFound,
                      onEnable: _enableAndSearch,
                      onSearch: _preferences.onlineIcons.value
                          ? _searchIcon
                          : _enableAndSearch,
                      onRemove: _removeIcon,
                      onChoose: _chooseIcon,
                      options: _candidates.length,
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _title,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        hintText: 'Netflix, Gmail, Banco…',
                        prefixIcon: Icon(Icons.label_outline_rounded),
                      ),
                      validator: (v) => _required(v, 'Ponle un nombre'),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _username,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Usuario o correo',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.key_rounded),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: _obscure ? 'Mostrar' : 'Ocultar',
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                            IconButton(
                              tooltip: 'Generar contraseña',
                              icon: Icon(
                                Icons.auto_awesome_rounded,
                                color: colors.accent,
                              ),
                              onPressed: _generate,
                            ),
                          ],
                        ),
                      ),
                      validator: (v) => _required(v, 'Escribe la contraseña'),
                    ),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _password,
                      builder: (context, value, _) => value.text.isEmpty
                          ? const SizedBox.shrink()
                          : PasswordStrengthBar(password: value.text),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _website,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Sitio web (opcional)',
                        prefixIcon: Icon(Icons.language_rounded),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _CategoryPicker(
                      selected: _category,
                      suggested: !_categoryChosen && _category != null,
                      onChanged: (category) => setState(() {
                        _category = category;
                        _categoryChosen = true;
                      }),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _notes,
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Notas (opcional)',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: FilledButton(
                  onPressed: _submit,
                  child: Text(_isEditing ? 'Guardar cambios' : 'Guardar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconHeader extends StatelessWidget {
  const _IconHeader({
    required this.title,
    required this.icon,
    required this.enabled,
    required this.searching,
    required this.notFound,
    required this.onEnable,
    required this.onSearch,
    required this.onRemove,
    required this.onChoose,
    required this.options,
  });

  final String title;
  final Uint8List? icon;
  final bool enabled;
  final bool searching;
  final bool notFound;
  final VoidCallback onEnable;
  final VoidCallback onSearch;
  final VoidCallback onRemove;
  final VoidCallback onChoose;
  final int options;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final String status;
    final Widget? action;
    if (searching) {
      status = 'Buscando ícono…';
      action = null;
    } else if (icon != null) {
      status = options > 1
          ? 'Ícono listo. Encontramos $options opciones.'
          : 'Ícono listo.';
      action = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(onPressed: onChoose, child: const Text('Elegir otro')),
          TextButton(
            onPressed: onRemove,
            style: TextButton.styleFrom(foregroundColor: colors.textSecondary),
            child: const Text('Quitar'),
          ),
        ],
      );
    } else if (!enabled) {
      status = 'Muestra el ícono de la app o del sitio.';
      action = TextButton.icon(
        onPressed: onEnable,
        icon: const Icon(Icons.image_search_rounded, size: 18),
        label: const Text('Buscar ícono'),
      );
    } else if (notFound) {
      status = 'No encontramos un ícono. Prueba escribir la página web.';
      action = TextButton(
        onPressed: onSearch,
        child: const Text('Buscar de nuevo'),
      );
    } else {
      status = 'Escribe el nombre o la página web y buscaremos su ícono.';
      action = title.trim().isEmpty
          ? null
          : TextButton(onPressed: onSearch, child: const Text('Buscar ícono'));
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              EntryAvatar(title: title, icon: icon, size: 60),
              if (searching)
                const SizedBox(
                  width: 68,
                  height: 68,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                    height: 1.3,
                  ),
                ),
                if (action != null)
                  Align(alignment: Alignment.centerLeft, child: action),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconChooser extends StatelessWidget {
  const _IconChooser({required this.candidates, required this.selected});

  final List<IconCandidate> candidates;
  final Uint8List? selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Elige el ícono correcto',
              style: textTheme.titleLarge?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '¿No está? Escribe la página web exacta y busca de nuevo.',
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                itemCount: candidates.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 110,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (context, index) {
                  final candidate = candidates[index];
                  final isSelected =
                      selected != null &&
                      _sameBytes(selected!, candidate.bytes);
                  return Material(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(candidate.bytes),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? colors.accent
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            EntryAvatar(
                              title: '',
                              icon: candidate.bytes,
                              size: 56,
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: Text(
                                candidate.label,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _sameBytes(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.selected,
    required this.suggested,
    required this.onChanged,
  });

  final PasswordCategory? selected;
  final bool suggested;
  final ValueChanged<PasswordCategory?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Categoría'),
                if (suggested)
                  TextSpan(
                    text: '  ·  sugerida',
                    style: TextStyle(
                      color: colors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            style: textTheme.titleSmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in PasswordCategory.values)
              ChoiceChip(
                avatar: Icon(
                  category.icon,
                  size: 18,
                  color: selected == category
                      ? colors.onButton
                      : colors.textSecondary,
                ),
                label: Text(category.label),
                selected: selected == category,
                showCheckmark: false,
                onSelected: (on) => onChanged(on ? category : null),
              ),
          ],
        ),
      ],
    );
  }
}
