abstract class AppBackend {
  Future<List<Map<String, dynamic>>> read(String password);

  Future<void> write(String password, List<Map<String, dynamic>> data);
}
