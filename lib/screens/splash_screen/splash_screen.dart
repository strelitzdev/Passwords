import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:passwords/bloc/app_bloc/app_bloc.dart';
import 'package:passwords/router/router.gr.dart';

@RoutePage()
class SplashScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppBloc, AppState>(
      listener: (context, state) {
        if (state is BackendNotSelectedAppState) {
          context.router.replaceAll([const CreateDatabaseRoute()]);
        } else if (state is LockedAppState) {
          context.router.replaceAll([const UnlockRoute()]);
        } else {
          context.router.replaceAll([const CreateDatabaseRoute()]);
        }
      },
      child: Scaffold(),
    );
  }
}
