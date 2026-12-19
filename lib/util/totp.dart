import 'dart:typed_data';

import 'package:crypto/crypto.dart';

enum TotpAlgorithm { sha1, sha256, sha512 }

/// Generates RFC 6238 codes from a Base32-encoded shared secret.
///
/// Defaults to six digits, SHA-1, a 30-second step, and the Unix epoch.
/// Supply [time] for deterministic generation; otherwise the current time is used.
class TOTP {
  static String generateTotp(
    String secret, {
    DateTime? time,
    int digits = 6,
    int period = 30,
    TotpAlgorithm algorithm = TotpAlgorithm.sha1,
    int initialTime = 0,
  }) {
    if (digits < 6 || digits > 8) {
      throw ArgumentError.value(digits, 'digits', 'Must be between 6 and 8');
    }
    if (period <= 0) {
      throw ArgumentError.value(period, 'period', 'Must be positive');
    }
    if (initialTime < 0) {
      throw ArgumentError.value(
        initialTime,
        'initialTime',
        'Must be non-negative',
      );
    }

    final milliseconds = (time ?? DateTime.now()).millisecondsSinceEpoch;
    if (milliseconds < 0 || milliseconds ~/ 1000 < initialTime) {
      throw ArgumentError('Time must not precede the initial Unix timestamp');
    }
    var counter = (milliseconds ~/ 1000 - initialTime) ~/ period;
    final message = Uint8List(8);
    for (var index = message.length - 1; index >= 0; index--) {
      message[index] = counter & 0xff;
      counter ~/= 256;
    }

    final hash = switch (algorithm) {
      TotpAlgorithm.sha1 => sha1,
      TotpAlgorithm.sha256 => sha256,
      TotpAlgorithm.sha512 => sha512,
    };
    final digest = Hmac(hash, _decodeBase32(secret)).convert(message).bytes;
    final offset = digest.last & 0x0f;
    final binary =
        (digest[offset] & 0x7f) * 0x1000000 +
        digest[offset + 1] * 0x10000 +
        digest[offset + 2] * 0x100 +
        digest[offset + 3];
    var modulus = 1;
    for (var index = 0; index < digits; index++) {
      modulus *= 10;
    }
    return (binary % modulus).toString().padLeft(digits, '0');
  }

  static List<int> _decodeBase32(String secret) {
    final normalized = secret.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    final match = RegExp(r'^([A-Z2-7]+)(=*)$').firstMatch(normalized);
    if (match == null) {
      throw const FormatException('Secret must be a non-empty Base32 string');
    }
    final encoded = match.group(1)!;
    final padding = match.group(2)!;
    final remainder = encoded.length % 8;
    if (!const [0, 2, 4, 5, 7].contains(remainder) ||
        (padding.isNotEmpty &&
            (remainder == 0 || padding.length != 8 - remainder))) {
      throw const FormatException('Invalid Base32 length or padding');
    }

    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
    final bytes = <int>[];
    var buffer = 0;
    var bits = 0;
    for (final character in encoded.split('')) {
      buffer = (buffer << 5) | alphabet.indexOf(character);
      bits += 5;
      if (bits >= 8) {
        bits -= 8;
        bytes.add((buffer >> bits) & 0xff);
        buffer &= (1 << bits) - 1;
      }
    }
    if (buffer != 0) {
      throw const FormatException('Non-zero Base32 padding bits');
    }
    return bytes;
  }
}
