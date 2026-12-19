// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i6;
import 'package:material_ui/material_ui.dart' as _i7;
import 'package:passwords/model/password_entry.dart' as _i8;
import 'package:passwords/screens/add_password_screen/add_password_screen.dart'
    as _i1;
import 'package:passwords/screens/create_database_screen/create_database_screen.dart'
    as _i2;
import 'package:passwords/screens/passwords_screen/passwords_screen.dart'
    as _i3;
import 'package:passwords/screens/splash_screen/splash_screen.dart' as _i4;
import 'package:passwords/screens/unlock_screen/unlock_screen.dart' as _i5;

/// generated route for
/// [_i1.AddPasswordScreen]
class AddPasswordRoute extends _i6.PageRouteInfo<AddPasswordRouteArgs> {
  AddPasswordRoute({
    _i7.Key? key,
    _i8.PasswordEntry? entry,
    List<_i6.PageRouteInfo>? children,
  }) : super(
         AddPasswordRoute.name,
         args: AddPasswordRouteArgs(key: key, entry: entry),
         initialChildren: children,
       );

  static const String name = 'AddPasswordRoute';

  static _i6.PageInfo page = _i6.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddPasswordRouteArgs>(
        orElse: () => const AddPasswordRouteArgs(),
      );
      return _i1.AddPasswordScreen(key: args.key, entry: args.entry);
    },
  );
}

class AddPasswordRouteArgs {
  const AddPasswordRouteArgs({this.key, this.entry});

  final _i7.Key? key;

  final _i8.PasswordEntry? entry;

  @override
  String toString() {
    return 'AddPasswordRouteArgs{key: $key, entry: $entry}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddPasswordRouteArgs) return false;
    return key == other.key && entry == other.entry;
  }

  @override
  int get hashCode => key.hashCode ^ entry.hashCode;
}

/// generated route for
/// [_i2.CreateDatabaseScreen]
class CreateDatabaseRoute extends _i6.PageRouteInfo<void> {
  const CreateDatabaseRoute({List<_i6.PageRouteInfo>? children})
    : super(CreateDatabaseRoute.name, initialChildren: children);

  static const String name = 'CreateDatabaseRoute';

  static _i6.PageInfo page = _i6.PageInfo(
    name,
    builder: (data) {
      return const _i2.CreateDatabaseScreen();
    },
  );
}

/// generated route for
/// [_i3.PasswordsScreen]
class PasswordsRoute extends _i6.PageRouteInfo<void> {
  const PasswordsRoute({List<_i6.PageRouteInfo>? children})
    : super(PasswordsRoute.name, initialChildren: children);

  static const String name = 'PasswordsRoute';

  static _i6.PageInfo page = _i6.PageInfo(
    name,
    builder: (data) {
      return const _i3.PasswordsScreen();
    },
  );
}

/// generated route for
/// [_i4.SplashScreen]
class SplashRoute extends _i6.PageRouteInfo<void> {
  const SplashRoute({List<_i6.PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static _i6.PageInfo page = _i6.PageInfo(
    name,
    builder: (data) {
      return const _i4.SplashScreen();
    },
  );
}

/// generated route for
/// [_i5.UnlockScreen]
class UnlockRoute extends _i6.PageRouteInfo<void> {
  const UnlockRoute({List<_i6.PageRouteInfo>? children})
    : super(UnlockRoute.name, initialChildren: children);

  static const String name = 'UnlockRoute';

  static _i6.PageInfo page = _i6.PageInfo(
    name,
    builder: (data) {
      return const _i5.UnlockScreen();
    },
  );
}
