part of 'app_bloc.dart';

abstract class AppState {}

class InitialAppState extends AppState {}

class BackendNotSelectedAppState extends AppState {}

class LockedAppState extends AppState {
  final UnlockError? error;

  LockedAppState({this.error});
}

class UnlockingAppState extends AppState {}

// Potentially a bad idea to store the password in memory like this?
class UnlockedAppState extends AppState {
  final String password;
  final List<PasswordEntry> passwords;

  UnlockedAppState({required this.password, this.passwords = const []});

  UnlockedAppState copyWith({
    String? password,
    List<PasswordEntry>? passwords,
  }) {
    return UnlockedAppState(
      password: password ?? this.password,
      passwords: passwords ?? this.passwords,
    );
  }
}
