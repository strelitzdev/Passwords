import 'package:auto_route/auto_route.dart';
import 'package:passwords/router/router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashRoute.page, initial: true),
    AutoRoute(page: CreateDatabaseRoute.page),
    AutoRoute(page: UnlockRoute.page),
    AutoRoute(page: PasswordsRoute.page),
    AutoRoute(page: AddPasswordRoute.page),
  ];
}
