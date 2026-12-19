class PasswordEntry {
  final int id;
  final String url;
  final String username;
  final String password;
  final String totpSecret;
  final String note;

  PasswordEntry({
    required this.id,
    required this.url,
    required this.username,
    required this.password,
    required this.totpSecret,
    required this.note,
  });

  static const String tableName = 'password';

  PasswordEntry copyWith({
    int? id,
    String? url,
    String? username,
    String? password,
    String? totpSecret,
    String? note,
  }) {
    return PasswordEntry(
      id: id ?? this.id,
      url: url ?? this.url,
      username: username ?? this.username,
      password: password ?? this.password,
      totpSecret: totpSecret ?? this.totpSecret,
      note: note ?? this.note,
    );
  }

  factory PasswordEntry.fromJson(Map<String, dynamic> json) {
    return PasswordEntry(
      id: json['id'] as int,
      url: json['url'] as String,
      username: json['username'] as String,
      password: json['password'] as String,
      totpSecret: json['totpSecret'] as String,
      note: json['note'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'url': url,
      'username': username,
      'password': password,
      'totpSecret': totpSecret,
      'note': note,
    };
  }
}
