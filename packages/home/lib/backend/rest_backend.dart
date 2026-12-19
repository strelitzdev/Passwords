import 'package:home/backend/app_backend.dart';

class RestBackend implements AppBackend {
  @override
  Future<List<Map<String, dynamic>>> read(String password) {
    throw UnimplementedError();
  }

  @override
  Future<void> write(String password, List<Map<String, dynamic>> data) {
    throw UnimplementedError();
  }
}
