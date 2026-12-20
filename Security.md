# Security review: `packages/home/lib/aes256_gcm.dart`

Scope: the password-protected vault encryption in
[`aes256_gcm.dart`](packages/home/lib/aes256_gcm.dart), plus closely related
issues found in its callers.

Severity: **Critical** → **High** → **Medium** → **Low** → **Info**.

## Summary

| # | Severity | Issue | Location |
|---|----------|-------|----------|
| 1 | Medium | Concurrent writes can complete out of order (lost updates) | `aes256_gcm.dart:54` |
| 2 | Medium | Silent fallback to the pure-Dart (table-based) AES implementation | `aes256_gcm.dart:41` |
| 3 | Medium | No master password strength requirement | `aes256_gcm.dart:157` |
| 4 | Low | ~~Header allows up to 1 GiB of Argon2 memory~~ (fixed: 256 MiB cap) | `aes256_gcm.dart:36`, `:123` |
| 5 | Low | Secrets are copied around memory and never wiped | `aes256_gcm.dart:143`, `:174` |
| 6 | Low | Leftover temp files and non-durable rename | `aes256_gcm.dart:85`, `:93` |
| 7 | Low | Whole file read into memory without a size limit | `aes256_gcm.dart:110` |
| 8 | Info | Wrong password and corrupted file are indistinguishable | `aes256_gcm.dart:150` |
| 9 | Info | No format version or algorithm identifier | `aes256_gcm.dart:22` |
| 10 | Info | Doc comment names the wrong Apple API | `aes256_gcm.dart:13` |
| R2 | Low | Vault is included in device/cloud backups | `android/app/src/main/AndroidManifest.xml` |
| R3 | Low | ~~Unlock failures are not handled~~ (fixed) | `lib/bloc/app_bloc/app_bloc.dart:30` |

## What is done well

- AES-256-GCM with a fresh 16-byte salt **and** 12-byte nonce from
  libsodium's CSPRNG on every save. Each save derives a new key, so nonce reuse
  under one key is not a practical concern.
- Argon2id via libsodium (64 MiB, 3 iterations, 1 lane) in a background
  isolate; the cost parameters are stored in the header.
- Magic, Argon2 parameters, and salt are authenticated as AAD, so tampering
  with them (including parameter downgrades) makes decryption fail. New files
  are always written with the built-in parameters, so a weakened header is
  never carried forward.
- Header parameters are bounds-checked before running Argon2.
- Passwords are NFC-normalized before key derivation.
- Writes go to a temp file that is flushed and renamed over the vault.
- The native implementations (CryptoKit on Apple, `javax.crypto` on Android)
  report tag failures as `INCORRECT_MAC`, which is mapped to
  `FormatException('Authentication failed.')`.

## Findings in `aes256_gcm.dart`

### 1. Medium: concurrent writes can complete out of order

`encryptToFile` has no serialization. Each call spends a variable amount of
time in Argon2 (background isolate) and the platform channel before renaming.
If two saves overlap, the one that *started* first can *finish* last and
overwrite the newer vault with an older snapshot. Bloc `on<…>` handlers run
concurrently by default, so two quick add/update/delete actions can trigger
exactly this.

**Fix:** serialize writes per file (e.g. chain them on a `Future`/mutex inside
`encryptToFile` or `LocalBackend.write`), and/or use the `sequential()`
transformer from `bloc_concurrency` for the mutating events.

### 2. Medium: silent fallback to pure-Dart AES

`FlutterAesGcm` falls back to `BackgroundAesGcm` → `DartAesGcm`, which uses
secret-indexed lookup tables (cache-timing side channels), when:

- the plugin is not registered (Windows, Linux, `flutter test`), or
- it is called from a non-root isolate (platform channels unavailable), or
- the input is at least the channel queue limit (20 MiB or 100 MiB
  depending on platform).

Nothing signals that the fallback happened.

**Fix:** if native AES is a requirement, fail closed. For example, check
`FlutterCryptography.isPluginPresent` and the platform, and throw on other
platforms; or at least log or assert in debug builds. Otherwise, document that
the fallback is acceptable.

### 3. Medium: no master password strength requirement

`_checkPassword` only rejects the empty string. The vault file can be copied
and attacked offline, so the master password is the dominant security factor;
Argon2 only multiplies the cost of each guess.

**Fix:** enforce a minimum length (e.g. 12+ characters) and/or a strength
estimate (zxcvbn-style) when *creating* or *changing* the master password, in
the UI or here. Do not apply it in `decryptFile`, so existing vaults still open.

### 4. Low: header allows up to 1 GiB of Argon2 memory

`_maxMemoryKiB` is 1 GiB. A file whose header was edited to request that much
memory will likely be killed by the OS on a phone during unlock. Authentication
fails afterwards anyway, but the app crashes first. This requires write access
to the vault, so the impact is limited to denial of service.

**Fix:** lower the bound to something a phone can actually run (e.g. 256 MiB)
while staying above the default of 64 MiB.

**Status:** fixed. `_maxMemoryKiB` is now 256 MiB (4× the default cost).

### 5. Low: secrets are copied around memory and never wiped

`SecretKeyData.destroy()` wipes only the Dart copy of the key. Not wiped:

- the `password` `String` and its NFC-normalized copy (Dart strings are
  immutable), which are also copied into the Argon2 isolate;
- key, plaintext, and ciphertext buffers sent over the platform channel,
  which the message codec copies into Java `byte[]` / Swift `Data`;
- the plaintext returned by the plugin and the extra copy made by
  `Uint8List.fromList` in `decryptFile`, plus the caller's `data` argument.

This is mostly inherent to Dart/Flutter. Treat the key wiping as best effort,
and avoid unnecessary copies (e.g. return the plugin's buffer directly).

### 6. Low: leftover temp files and non-durable rename

- If the app is killed between `writeAsBytes` and `rename`, the
  `database.enc.<random>.tmp` file is left behind and never cleaned up. It is
  encrypted, but stale copies accumulate.
- The parent directory is not fsynced after `rename`, so after a power loss
  the rename itself may be lost. The previous vault survives, so this costs
  the latest change but does not corrupt anything.

**Fix:** delete `*.tmp` siblings of the vault on startup or before writing.
Directory fsync is not exposed by `dart:io`, so accept that limitation.

### 7. Low: whole file read without a size limit

`decryptFile` reads the entire file into memory before validating it. A huge
file at the vault path exhausts memory. Low impact because it requires write
access to the app's data directory.

**Fix:** check `await file.length()` against a sane maximum first.

### 8. Info: wrong password and corrupted file look the same

Both raise `FormatException('Authentication failed.')`, so the UI cannot tell
"wrong password" from "file damaged or modified". This is inherent to AEAD
without a separate password verifier. Word the UI message to cover both cases.

### 9. Info: no format version or algorithm identifier

Only the Argon2 cost parameters are stored. Changing the cipher, KDF, salt
size, or header layout later needs a new magic value or a version byte. This
was a deliberate simplification; record it so a future change does not break
existing vaults silently.

### 10. Info: doc comment names the wrong Apple API

The class doc says Apple platforms use CommonCrypto. The plugin
(`cryptography_flutter` 2.3.4) uses **CryptoKit** (`AES.GCM.seal/open`).

## Related issues in callers

### R2. Low: vault is included in device/cloud backups

`AndroidManifest.xml` does not set `android:allowBackup` or backup rules, so
Android Auto Backup uploads the app data directory, including `database.enc`,
to the user's Google account. On iOS, the Documents directory is included in
iCloud/device backups. The file is encrypted, but each backup is another copy
an attacker could attack offline.

**Fix:** exclude the vault from backups (Android `dataExtractionRules` /
`fullBackupContent`, iOS `isExcludedFromBackup`), or accept and document it as
a feature.

### R3. Low: unlock failures are not handled

`AppBackendUnlockEvent` awaits `backend.read(...)` without a `try`/`catch`. A
wrong password throws `FormatException` inside the bloc handler, so no
"wrong password" state is emitted and the user gets no feedback.

**Fix:** catch `FormatException` and emit a locked/error state.

**Status:** fixed. The handler emits `UnlockingAppState`, then either
`UnlockedAppState` or `LockedAppState(error: …)`, and the unlock screen shows
the error under the password field.