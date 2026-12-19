part of 'app_bloc.dart';

abstract class AppEvent {}

class AppLoadEvent extends AppEvent {}

class AppBackendUnlockEvent extends AppEvent {
  final String password;

  AppBackendUnlockEvent({required this.password});
}

class AppAddPasswordEvent extends AppEvent {
  final String url;
  final String username;
  final String password;
  final String totpSecret;
  final String note;

  AppAddPasswordEvent({
    required this.url,
    required this.username,
    required this.password,
    required this.totpSecret,
    required this.note,
  });
}

class AppUpdatePasswordEvent extends AppEvent {
  final int id;
  final String url;
  final String username;
  final String password;
  final String totpSecret;
  final String note;

  AppUpdatePasswordEvent({
    required this.id,
    required this.url,
    required this.username,
    required this.password,
    required this.totpSecret,
    required this.note,
  });
}

class AppDeletePasswordEvent extends AppEvent {
  final int id;

  AppDeletePasswordEvent({required this.id});
}
