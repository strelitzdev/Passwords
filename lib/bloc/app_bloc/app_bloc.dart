import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:home/home.dart';
import 'package:passwords/model/password_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_event.dart';
part 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc() : super(InitialAppState()) {
    on<AppLoadEvent>((event, emit) async {
      final prefs = await SharedPreferences.getInstance();

      // Check if backend has been selected
      final backendType = prefs.getInt('type');
      if (backendType == null) {
        emit(BackendNotSelectedAppState());
        return;
      }

      GetIt.I.registerSingleton<AppBackend>(
        backendType == 0 ? LocalBackend() : RestBackend(),
      );

      emit(LockedAppState());
    });
    on<AppBackendUnlockEvent>((event, emit) async {
      final backend = GetIt.I.get<AppBackend>();
      final entries = await backend.read(event.password);

      emit(
        UnlockedAppState(
          password: event.password,
          passwords: List.generate(
            entries.length,
            (index) => PasswordEntry.fromJson(entries[index]),
          ),
        ),
      );
    });
    on<AppAddPasswordEvent>((event, emit) async {
      assert(state is UnlockedAppState);

      final newState = state as UnlockedAppState;
      final newEntry = {
        'id': newState.passwords.isEmpty ? 0 : newState.passwords.last.id + 1,
        'url': event.url,
        'username': event.username,
        'password': event.password,
        'totpSecret': event.totpSecret,
        'note': event.note,
      };

      final backend = GetIt.I.get<AppBackend>();
      await backend.write(event.password, [
        ...List.generate(
          newState.passwords.length,
          (index) => newState.passwords[index].toJson(),
        ),
        newEntry,
      ]);

      emit(
        newState.copyWith(
          passwords: [...newState.passwords, PasswordEntry.fromJson(newEntry)],
        ),
      );
    });
    on<AppUpdatePasswordEvent>((event, emit) async {
      assert(state is UnlockedAppState);

      final newState = state as UnlockedAppState;
      final newList = List.generate(newState.passwords.length, (index) {
        final password = newState.passwords[index];

        if (password.id == event.id) {
          return PasswordEntry(
            id: event.id,
            url: event.url,
            username: event.username,
            password: event.password,
            totpSecret: event.totpSecret,
            note: event.note,
          );
        }

        return password;
      });

      final backend = GetIt.I.get<AppBackend>();
      await backend.write(
        newState.password,
        List.generate(newList.length, (index) => newList[index].toJson()),
      );

      emit(newState.copyWith(passwords: newList));
    });
    on<AppDeletePasswordEvent>((event, emit) async {
      assert(state is UnlockedAppState);

      final newState = state as UnlockedAppState;
      final newList = newState.passwords
          .where((password) => password.id != event.id)
          .toList();

      final backend = GetIt.I.get<AppBackend>();
      await backend.write(
        newState.password,
        List.generate(newList.length, (index) => newList[index].toJson()),
      );

      emit(newState.copyWith(passwords: newList));
    });
  }
}
