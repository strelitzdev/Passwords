# Passwords

A Flutter password manager with local encrypted storage, password generation,
and TOTP support. Server sync is not yet implemented.

## Getting started

Install Flutter with Dart 3.14.2 or newer, then run:

```sh
flutter pub get
flutter run
```

Run tests with `flutter test`.

## Android releases

Pushing a change to the `version` in `pubspec.yaml` to `main` builds an APK
and publishes it in a GitHub release tagged `v<version>`. Other changes to
`pubspec.yaml` do not create a release. The release APK currently uses the
Android debug signing key; configure a release signing key before distributing it.