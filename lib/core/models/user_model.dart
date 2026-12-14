enum UserRole {
  admin,
  owner,
  user;

  static UserRole fromString(String? value) {
    return UserRole.values.firstWhere(
      (role) => role.name == value?.toLowerCase(),
      orElse: () => UserRole.user,
    );
  }
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? phone;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? storeName; // Khusus role owner
  final String password;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.address,
    this.latitude,
    this.longitude,
    this.storeName,
    this.password = '123456',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: UserRole.fromString(json['role'] as String?),
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      storeName: json['store_name'] as String?,
      password: json['password'] as String? ?? '123456',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'phone': phone,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'store_name': storeName,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? phone,
    String? address,
    double? latitude,
    double? longitude,
    String? storeName,
    String? password,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      storeName: storeName ?? this.storeName,
      password: password ?? this.password,
    );
  }
}
