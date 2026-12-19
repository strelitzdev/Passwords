import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

/// AES-256-GCM encryption with either a raw key or a password-protected file.
class Aes256Gcm {
  static const int keySize = 32;
  static const int nonceSize = 12;
  static const int tagSize = 16;
  static const int blockSize = 16;

  static const _magic = <int>[0x50, 0x47, 0x43, 0x4d];
  static const _versionRawPassword = 1;
  static const _versionNfcPassword = 2;
  static const _currentVersion = _versionNfcPassword;
  static const _headerSize = 5;
  static const _saltSize = 16;
  static const _prefixSize = _headerSize + _saltSize;
  static const _minimumFileSize = _prefixSize + nonceSize + tagSize;

  final Uint8List _key;
  final DartAesGcm _cipher = DartAesGcm.with256bits();

  Aes256Gcm(List<int> key) : _key = Uint8List.fromList(key) {
    if (_key.length != keySize) {
      throw ArgumentError('AES-256 requires a 32-byte key.');
    }
  }

  static Uint8List generateKey() => _randomBytes(keySize);

  /// Encrypts to nonce (12 bytes), ciphertext, and authentication tag (16 bytes).
  Uint8List encrypt(List<int> plaintext, {List<int> aad = const []}) {
    return encryptWithNonce(
      plaintext,
      nonce: _randomBytes(nonceSize),
      aad: aad,
    );
  }

  /// Encrypts with a caller-provided nonce, which must never be reused.
  Uint8List encryptWithNonce(
    List<int> plaintext, {
    required List<int> nonce,
    List<int> aad = const [],
  }) {
    if (nonce.length != nonceSize) {
      throw ArgumentError('Nonce must be 12 bytes.');
    }
    final key = SecretKeyData(
      Uint8List.fromList(_key),
      overwriteWhenDestroyed: true,
    );
    try {
      final box = _cipher.encryptSync(
        plaintext,
        secretKeyData: key,
        nonce: nonce,
        aad: aad,
      );
      return Uint8List.fromList([
        ...nonce,
        ...box.cipherText,
        ...box.mac.bytes,
      ]);
    } finally {
      key.destroy();
    }
  }

  /// Decrypts raw-key data, throwing [FormatException] if authentication fails.
  Uint8List decrypt(List<int> encrypted, {List<int> aad = const []}) {
    if (encrypted.length < nonceSize + tagSize) {
      throw const FormatException('Invalid encrypted data.');
    }
    final input = Uint8List.fromList(encrypted);
    final box = SecretBox(
      input.sublist(nonceSize, input.length - tagSize),
      nonce: input.sublist(0, nonceSize),
      mac: Mac(input.sublist(input.length - tagSize)),
    );
    final key = SecretKeyData(
      Uint8List.fromList(_key),
      overwriteWhenDestroyed: true,
    );
    try {
      return Uint8List.fromList(
        _cipher.decryptSync(box, secretKeyData: key, aad: aad),
      );
    } on SecretBoxAuthenticationError {
      throw const FormatException('Authentication failed.');
    } finally {
      key.destroy();
    }
  }

  /// Encrypts [data] and atomically writes it to [file], replacing any
  /// existing contents.
  ///
  /// The payload is written to a temporary file in the same directory and then
  /// renamed over [file], so an interrupted write leaves the previous file
  /// intact rather than truncated.
  ///
  /// The file stores a header, a 16-byte salt, and the raw-key encrypted
  /// payload. The header and salt are authenticated. The key is derived using
  /// Argon2id with 19 MiB of memory, two iterations and one lane.
  ///
  /// New files are written as version 2, which NFC-normalizes the password
  /// before key derivation so visually identical passwords entered on
  /// different platforms or keyboards produce the same key. Version 1 files
  /// (password used as-is) can still be decrypted and are upgraded on the
  /// next write.
  static Future<void> encryptToFile(
    List<int> data, {
    required String password,
    required File file,
  }) async {
    _checkPassword(password);

    final plaintext = Uint8List.fromList(data);
    final payload = await Isolate.run(
      () => _encryptPayload(plaintext, password),
    );

    await _writeAtomically(file, payload);
  }

  static Future<void> _writeAtomically(File file, Uint8List bytes) async {
    final suffix = _randomBytes(8)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    final temp = File('${file.path}.$suffix.tmp');

    try {
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename(file.path);
    } catch (_) {
      if (await temp.exists()) {
        await temp.delete();
      }
      rethrow;
    }
  }

  static Future<Uint8List> _encryptPayload(
    Uint8List plaintext,
    String password,
  ) async {
    final salt = _randomBytes(_saltSize);
    final prefix = Uint8List.fromList([..._magic, _currentVersion, ...salt]);
    final key = await _deriveKey(unorm.nfc(password), salt);
    final cipher = Aes256Gcm(key);

    try {
      final encrypted = cipher.encrypt(plaintext, aad: prefix);
      return Uint8List.fromList([...prefix, ...encrypted]);
    } finally {
      cipher._key.fillRange(0, keySize, 0);
      key.fillRange(0, key.length, 0);
    }
  }

  /// Reads and authenticates [file], returning decrypted bytes in memory.
  ///
  /// Throws [FormatException] for invalid, modified, or unauthentic data.
  static Future<Uint8List> decryptFile(
    File file, {
    required String password,
  }) async {
    _checkPassword(password);
    final data = await file.readAsBytes();
    return Isolate.run(() => _decryptPayload(data, password));
  }

  static Future<Uint8List> _decryptPayload(
    Uint8List data,
    String password,
  ) async {
    if (data.length < _minimumFileSize) {
      throw const FormatException('Invalid encrypted file.');
    }
    for (var i = 0; i < _magic.length; i++) {
      if (data[i] != _magic[i]) {
        throw const FormatException('Unsupported encrypted file format.');
      }
    }
    final keyPassword = switch (data[_magic.length]) {
      _versionRawPassword => password,
      _versionNfcPassword => unorm.nfc(password),
      _ => throw const FormatException('Unsupported encrypted file format.'),
    };
    final prefix = Uint8List.sublistView(data, 0, _prefixSize);
    final salt = Uint8List.sublistView(data, _headerSize, _prefixSize);
    final key = await _deriveKey(keyPassword, salt);
    final cipher = Aes256Gcm(key);
    try {
      return cipher.decrypt(
        Uint8List.sublistView(data, _prefixSize),
        aad: prefix,
      );
    } finally {
      cipher._key.fillRange(0, keySize, 0);
      key.fillRange(0, key.length, 0);
    }
  }

  static void _checkPassword(String password) {
    if (password.isEmpty) {
      throw ArgumentError('Password must not be empty.');
    }
  }

  static Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(length, (_) => random.nextInt(256)),
    );
  }
}

Future<Uint8List> _deriveKey(String password, Uint8List salt) async {
  final key = await Argon2id(
    parallelism: 1,
    memory: 19 * 1024,
    iterations: 2,
    hashLength: Aes256Gcm.keySize,
  ).deriveKeyFromPassword(password: password, nonce: salt);
  try {
    return Uint8List.fromList(await key.extractBytes());
  } finally {
    key.destroy();
  }
}
