import 'dart:convert';
import 'dart:io';

import 'package:home/aes256_gcm.dart';
import 'package:home/backend/app_backend.dart';
import 'package:path_provider/path_provider.dart';

// Probably shouldn't be overwriting the entire database each time; consider appending or updating entries instead.
class LocalBackend implements AppBackend {
  @override
  Future<List<Map<String, dynamic>>> read(String password) async {
    final appDir = await getApplicationDocumentsDirectory();
    final data = await Aes256Gcm.decryptFile(
      File('${appDir.path}/database.enc'),
      password: password,
    );

    final jsonData = jsonDecode(utf8.decode(data));

    return List<Map<String, dynamic>>.from(jsonData);
  }

  @override
  Future<void> write(String password, List<Map<String, dynamic>> data) async {
    final appDir = await getApplicationDocumentsDirectory();
    await Aes256Gcm.encryptToFile(
      utf8.encode(jsonEncode(data)),
      file: File('${appDir.path}/database.enc'),
      password: password,
    );
  }
}
