import 'package:passwords/enum/backend_type.dart';

class Database {
  final String name;
  final String path;
  final BackendType type;
  
  Database(this.name, this.path, this.type);
}