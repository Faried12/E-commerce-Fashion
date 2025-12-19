class User {
  final String id;
  final String username;
  final String name;
  final String email;
  final String password;
  final String role; // 'admin' or 'user'
  final String? phone;
  final String? address;

  const User({
    required this.id,
    required this.username,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone,
    this.address,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'phone': phone,
      'address': address,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      username: json['username'] ?? json['name'] ?? '',
      name: json['name'] ?? json['username'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      role: json['role'] ?? 'user',
      phone: json['phone'],
      address: json['address'],
    );
  }

  User copyWith({
    String? id,
    String? username,
    String? name,
    String? email,
    String? password,
    String? role,
    String? phone,
    String? address,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }
}
