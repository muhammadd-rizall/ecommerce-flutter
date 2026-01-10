import 'dart:convert';

class ModelUser {
  final int id;
  final String name;
  final String email;
  final String role;

  ModelUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  // Dari JSON ke ModelUser
  factory ModelUser.fromJson(Map<String, dynamic> json) {
    return ModelUser(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
    );
  }

  // Dari ModelUser ke JSON (misal untuk POST/PUT, password tidak termasuk)
  Map<String, dynamic> toJson({String? password}) {
    final map = {
      'name': name,
      'email': email,
      'role': role,
    };

    if (password != null) {
      map['password'] = password; // optional, untuk register
    }

    return map;
  }

  // List<ModelUser> dari JSON string
  static List<ModelUser> listFromJson(String jsonStr) {
    final data = jsonDecode(jsonStr) as List;
    return data.map((e) => ModelUser.fromJson(e)).toList();
  }
}
