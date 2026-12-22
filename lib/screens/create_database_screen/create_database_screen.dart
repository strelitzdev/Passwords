import 'dart:convert';
import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:home/home.dart';
import 'package:material_ui/material_ui.dart';
import 'package:passwords/bloc/app_bloc/app_bloc.dart';
import 'package:passwords/router/router.gr.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

@RoutePage()
class CreateDatabaseScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<CreateDatabaseScreen> createState() => _CreateDatabaseScreenState();
}

class _CreateDatabaseScreenState extends State<CreateDatabaseScreen> {
  final _urlController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  BackendType _selectedBackend = .local;
  bool _creating = false;

  Future<void> _continue() async {
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (password != confirmPassword) {
      AppSnackbar.error(context, 'Passwords do not match');
      return;
    }

    if (password.length < 8) {
      AppSnackbar.error(context, 'Password must be at least 8 characters long');
      return;
    }

    setState(() => _creating = true);

    try {
      final appDir = await getApplicationDocumentsDirectory();

      if (_selectedBackend == .local) {
        await Aes256Gcm.encryptToFile(
          utf8.encode('[]'),
          password: _passwordController.text,
          file: File('${appDir.path}/database.enc'),
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('type', BackendType.local.index);

        GetIt.instance.registerSingleton<AppBackend>(LocalBackend());
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _creating = false);
      AppSnackbar.error(context, "Error: $e");
      return;
    }

    if (!mounted) return;
    // add AppBackendUnlockEvent so that the PasswordsRoute is unlocked and not stuck on a spinner
    context.read<AppBloc>().add(AppBackendUnlockEvent(password: password));
    context.router.replaceAll([const PasswordsRoute()]);
  }

  @override
  void dispose() {
    _urlController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Scaffold(
      appBar: AppBar(title: const Text('Create database')),
      body: ListView(
        padding: EdgeInsets.all(tokens.spaceXl),
        children: [
          Text('Storage', style: context.textStyles.titleLarge),
          SizedBox(height: tokens.spaceMd),
          AppListTile(
            title: 'Local',
            subtitle: 'Store passwords on this device',
            selected: _selectedBackend == .local,
            leading: Icon(Icons.phone_android, color: context.colors.primary),
            trailing: Icon(
              _selectedBackend == .local
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: _selectedBackend == .local
                  ? context.colors.primary
                  : context.colors.onSurfaceVariant,
            ),
            onTap: () => setState(() => _selectedBackend = .local),
          ),
          SizedBox(height: tokens.spaceMd),
          AppListTile(
            title: 'Server',
            subtitle: 'Sync passwords with a server',
            selected: _selectedBackend == .remote,
            leading: Icon(Icons.dns_outlined, color: context.colors.primary),
            trailing: Icon(
              _selectedBackend == .remote
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: _selectedBackend == .remote
                  ? context.colors.primary
                  : context.colors.onSurfaceVariant,
            ),
            onTap: () {},
          ),
          SizedBox(height: tokens.spaceXl),
          if (_selectedBackend == .remote) ...[
            AppTextField(
              controller: _urlController,
              label: 'Server address',
              hint: 'https://passwords.example.com',
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              prefixIcon: const Icon(Icons.link),
            ),
            SizedBox(height: tokens.spaceMd),
          ],
          AppTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Enter your password',
            obscureText: true,
            prefixIcon: const Icon(Icons.lock),
          ),
          SizedBox(height: tokens.spaceMd),
          AppTextField(
            controller: _confirmPasswordController,
            label: 'Confirm Password',
            hint: 'Re-enter your password',
            obscureText: true,
            prefixIcon: const Icon(Icons.lock),
          ),
          SizedBox(height: tokens.spaceXxl),
          AppButton.filled(
            size: AppButtonSize.large,
            onPressed: _continue,
            label: 'Create',
            loading: _creating,
          ),
        ],
      ),
    );
  }
}
