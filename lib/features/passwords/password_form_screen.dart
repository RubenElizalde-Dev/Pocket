import 'package:material_ui/material_ui.dart';

import '../../core/theme/pocket_colors.dart';
import 'password_entry.dart';
import 'password_generator.dart';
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

  bool get _isEditing => widget.initial != null;

  @override
  void dispose() {
    _title.dispose();
    _username.dispose();
    _password.dispose();
    _website.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _generate() {
    setState(() {
      _password.text = PasswordGenerator.generate();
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
          )
        : initial.copyWith(
            title: _title.text.trim(),
            username: _username.text.trim(),
            password: _password.text,
            website: _website.text.trim(),
            notes: _notes.text.trim(),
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
                              tooltip: 'Generar contraseña segura',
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
                    const SizedBox(height: 14),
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
