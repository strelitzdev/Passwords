import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography_flutter/cryptography_flutter.dart';
import 'package:sodium/sodium_sumo.dart'
    show CryptoPwhashAlgorithm, SodiumSumoInit;
import 'package:unorm_dart/unorm_dart.dart' as unorm;

/// Password-protected AES-256-GCM file encryption.
///
/// AES-GCM uses the platform implementation (CommonCrypto on Apple platforms,
/// javax.crypto on Android) via `cryptography_flutter`. Keys are derived with
/// libsodium's Argon2id, and libsodium provides all random bytes. Platform
/// channels only work on the root isolate, so call this from the main isolate.
///
/// File layout: 4-byte magic, Argon2id memory cost in KiB and iteration count
/// (big-endian 32-bit each), 16-byte salt, 12-byte nonce, ciphertext, and
/// 16-byte authentication tag. Everything before the nonce is authenticated.
abstract final class Aes256Gcm {
  static const _magic = <int>[0x50, 0x47, 0x43, 0x4d];
  static const _headerSize = 4 + 4 + 4;
  static const _saltSize = 16;
  static const _nonceSize = 12;
  static const _tagSize = 16;
  static const _prefixSize = _headerSize + _saltSize;
  static const _minimumFileSize = _prefixSize + _nonceSize + _tagSize;

  /// Argon2id cost used for new files: 64 MiB, three iterations, one lane.
  static const _memoryKiB = 64 * 1024;
  static const _iterations = 3;

  /// Upper bounds accepted from a file header, so a crafted file cannot make
  /// key derivation exhaust memory or run for an unreasonable time.
  static const _maxMemoryKiB = 1024 * 1024;
  static const _maxIterations = 10;

  // Send every call to the platform implementation; the default policy keeps
  // inputs under 2000 bytes in pure Dart.
  static final _cipher = FlutterAesGcm.with256bits(
    channelPolicy: CryptographyChannelPolicy(
      minLength: 0,
      maxLength: FlutterCipher.defaultChannelPolicy.maxLength,
    ),
  );

  /// Encrypts [data] and atomically writes it to [file], replacing any
  /// existing contents.
  ///
  /// The payload is written to a temporary file in the same directory and then
  /// renamed over [file], so an interrupted write leaves the previous file
  /// intact rather than truncated.
  static Future<void> encryptToFile(
    List<int> data, {
    required String password,
    required File file,
  }) async {
    _checkPassword(password);
    final random = (await SodiumSumoInit.init()).randombytes;

    final salt = random.buf(_saltSize);
    final nonce = random.buf(_nonceSize);
    final header = ByteData(_headerSize)
      ..setUint32(4, _memoryKiB)
      ..setUint32(8, _iterations);
    final prefix = Uint8List.fromList([
      ...header.buffer.asUint8List()..setAll(0, _magic),
      ...salt,
    ]);

    final key = await _deriveKey(password, salt, _memoryKiB, _iterations);
    final SecretBox box;
    try {
      box = await _cipher.encrypt(
        data,
        secretKey: key,
        nonce: nonce,
        aad: prefix,
      );
    } finally {
      key.destroy();
    }

    final temp = File('${file.path}.${_hex(random.buf(8))}.tmp');
    try {
      await temp.writeAsBytes([
        ...prefix,
        ...nonce,
        ...box.cipherText,
        ...box.mac.bytes,
      ], flush: true);
      await temp.rename(file.path);
    } catch (_) {
      if (await temp.exists()) {
        await temp.delete();
      }
      rethrow;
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

    if (data.length < _minimumFileSize) {
      throw const FormatException('Invalid encrypted file.');
    }
    for (var i = 0; i < _magic.length; i++) {
      if (data[i] != _magic[i]) {
        throw const FormatException('Unsupported encrypted file format.');
      }
    }
    final header = ByteData.sublistView(data, 0, _headerSize);
    final memoryKiB = header.getUint32(4);
    final iterations = header.getUint32(8);
    if (memoryKiB < 8 ||
        memoryKiB > _maxMemoryKiB ||
        iterations < 1 ||
        iterations > _maxIterations) {
      throw const FormatException('Unsupported key derivation parameters.');
    }

    const nonceEnd = _prefixSize + _nonceSize;
    final box = SecretBox(
      data.sublist(nonceEnd, data.length - _tagSize),
      nonce: data.sublist(_prefixSize, nonceEnd),
      mac: Mac(data.sublist(data.length - _tagSize)),
    );
    final key = await _deriveKey(
      password,
      data.sublist(_headerSize, _prefixSize),
      memoryKiB,
      iterations,
    );
    try {
      return Uint8List.fromList(
        await _cipher.decrypt(
          box,
          secretKey: key,
          aad: Uint8List.sublistView(data, 0, _prefixSize),
        ),
      );
    } on SecretBoxAuthenticationError {
      throw const FormatException('Authentication failed.');
    } finally {
      key.destroy();
    }
  }

  static void _checkPassword(String password) {
    if (password.isEmpty) {
      throw ArgumentError('Password must not be empty.');
    }
  }

  static String _hex(Uint8List bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  /// Derives the AES key from the NFC-normalized password with libsodium's
  /// Argon2id in a background isolate, keeping the UI responsive.
  static Future<SecretKeyData> _deriveKey(
    String password,
    Uint8List salt,
    int memoryKiB,
    int iterations,
  ) async {
    final normalized = unorm.nfc(password);
    final bytes = await Isolate.run(() async {
      final sodium = await SodiumSumoInit.init();
      final key = sodium.crypto.pwhash.callStr(
        outLen: 32,
        password: normalized,
        salt: salt,
        opsLimit: iterations,
        memLimit: memoryKiB * 1024,
        alg: CryptoPwhashAlgorithm.argon2id13,
      );
      try {
        return key.extractBytes();
      } finally {
        key.dispose();
      }
    });
    return SecretKeyData(bytes, overwriteWhenDestroyed: true);
  }
}
