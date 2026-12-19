import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/theme/theme.dart';
import 'package:passwords/bloc/app_bloc/app_bloc.dart';
import 'package:passwords/model/password_entry.dart';
import 'package:passwords/screens/add_password_screen/password_generator_dialog.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class AddPasswordScreen extends StatefulWidget {
  const AddPasswordScreen({super.key, this.entry});

  final PasswordEntry? entry;

  @override
  State<AddPasswordScreen> createState() => _AddPasswordScreenState();
}

class _AddPasswordScreenState extends State<AddPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _totpSecretController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    if (entry != null) {
      _urlController.text = entry.url;
      _usernameController.text = entry.username;
      _passwordController.text = entry.password;
      _totpSecretController.text = entry.totpSecret;
      _noteController.text = entry.note;
    }
  }

  void _savePassword() {
    if (!_formKey.currentState!.validate()) return;

    final entry = widget.entry;
    final AppEvent event;
    if (entry == null) {
      event = AppAddPasswordEvent(
        url: _urlController.text.trim(),
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        totpSecret: _totpSecretController.text.trim(),
        note: _noteController.text,
      );
    } else {
      event = AppUpdatePasswordEvent(
        id: entry.id,
        url: _urlController.text.trim(),
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        totpSecret: _totpSecretController.text.trim(),
        note: _noteController.text,
      );
    }
    context.read<AppBloc>().add(event);
    context.router.pop();
  }

  Future<void> _generatePassword() async {
    final generatedPassword = await showDialog<String>(
      context: context,
      builder: (context) => const PasswordGeneratorDialog(),
    );

    if (generatedPassword == null || !mounted) return;

    _passwordController.value = TextEditingValue(
      text: generatedPassword,
      selection: TextSelection.collapsed(offset: generatedPassword.length),
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _totpSecretController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'Add password' : 'Edit password'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: .all(context.tokens.spaceXl),
          children: [
            AppTextField(
              controller: _urlController,
              label: 'Website',
              hint: 'https://example.com',
              keyboardType: .url,
              textInputAction: .next,
              validator: _requiredValidator,
            ),
            SizedBox(height: context.tokens.spaceLg),
            AppTextField(
              controller: _usernameController,
              label: 'Username',
              textInputAction: .next,
              validator: _requiredValidator,
            ),
            SizedBox(height: context.tokens.spaceLg),
            AppTextField(
              controller: _passwordController,
              label: 'Password',
              obscureText: true,
              textInputAction: .done,
              validator: _requiredValidator,
              suffixIcon: IconButton(
                tooltip: 'Generate password',
                onPressed: _generatePassword,
                icon: const Icon(Icons.auto_awesome),
              ),
            ),
            SizedBox(height: context.tokens.spaceLg),
            AppTextField(
              controller: _totpSecretController,
              label: 'TOTP secret',
              obscureText: true,
              textInputAction: .next,
            ),
            SizedBox(height: context.tokens.spaceLg),
            AppTextField(
              controller: _noteController,
              label: 'Note',
              textInputAction: .done,
              maxLines: 5,
            ),
            SizedBox(height: context.tokens.spaceXxl),
            AppButton.filled(
              size: .large,
              onPressed: _savePassword,
              label: 'Save',
            ),
          ],
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }
}
