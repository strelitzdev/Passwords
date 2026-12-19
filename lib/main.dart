import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home/home.dart';
import 'package:passwords/bloc/app_bloc/app_bloc.dart';
import 'package:passwords/router/router.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  final _appRouter = AppRouter();

  MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppBloc>(
      create: (context) => AppBloc()..add(AppLoadEvent()),
      child: MaterialApp.router(
        routerConfig: _appRouter.config(),
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        builder: (context, child) {
          return GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: child,
          );
        },
      ),
    );
  }
}
