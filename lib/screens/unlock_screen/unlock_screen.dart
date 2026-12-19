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

  Future<void> _confirm() async {
    final password = _passwordController.text.trim();

    context.read<AppBloc>().add(AppBackendUnlockEvent(password: password));
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppBloc, AppState>(
      listener: (context, state) {
        if (state is UnlockedAppState) {
          context.router.replaceAll([const PasswordsRoute()]);
        }
      },
      child: Scaffold(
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
                      ),
                      SizedBox(height: context.tokens.spaceXxl),
                      AppButton.filled(
                        size: AppButtonSize.large,
                        onPressed: _confirm,
                        label: 'Confirm',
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
