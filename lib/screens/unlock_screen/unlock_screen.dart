import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/theme/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:passwords/bloc/app_bloc/app_bloc.dart';
import 'package:passwords/router/router.gr.dart';

@RoutePage()
class UnlockScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  final TextEditingController _passwordController = TextEditingController();
  bool _showEmptyError = false;

  Future<void> _confirm() async {
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _showEmptyError = true);
      return;
    }

    context.read<AppBloc>().add(AppBackendUnlockEvent(password: password));
  }

  String? _errorText(AppState state) {
    if (_showEmptyError) return 'Enter your password';

    if (state is! LockedAppState) return null;

    return switch (state.error) {
      null => null,
      .incorrectPassword => 'Incorrect password, or the vault is damaged',
      .vaultNotFound => 'No vault found on this device',
      .unknown => 'Could not unlock the vault. Please try again',
    };
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppBloc, AppState>(
      listener: (context, state) {
        if (state is UnlockedAppState) {
          context.router.replaceAll([const PasswordsRoute()]);
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Unlock')),
        body: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(context.tokens.spaceXl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppTextField(
                        controller: _passwordController,
                        label: 'Password',
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        enabled: state is! UnlockingAppState,
                        errorText: _errorText(state),
                        onChanged: (_) {
                          if (_showEmptyError) {
                            setState(() => _showEmptyError = false);
                          }
                        },
                      ),
                      SizedBox(height: context.tokens.spaceXxl),
                      AppButton.filled(
                        size: AppButtonSize.large,
                        onPressed: _confirm,
                        label: 'Confirm',
                        loading: state is UnlockingAppState,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
