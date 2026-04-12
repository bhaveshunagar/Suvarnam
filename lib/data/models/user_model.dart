/// Represents the role of a user in the system.
enum UserRole { user, admin, superAdmin }

extension UserRoleExtension on UserRole {
  String get value {
    switch (this) {
      case UserRole.user:
        return 'user';
      case UserRole.admin:
        return 'admin';
      case UserRole.superAdmin:
        return 'super_admin';
    }
  }

  static UserRole fromString(String? value) {
    switch (value) {
      case 'admin':
        return UserRole.admin;
      case 'super_admin':
        return UserRole.superAdmin;
      default:
        return UserRole.user;
    }
  }

  bool get isAdmin => this == UserRole.admin || this == UserRole.superAdmin;
  bool get isSuperAdmin => this == UserRole.superAdmin;
}

class UserModel {
  final String id;
  final String email;
  final String? name;
  final String? avatarUrl;
  final UserRole role;
  final String? centerId;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.email,
    this.name,
    this.avatarUrl,
    this.role = UserRole.user,
    this.centerId,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      avatarUrl: json['avatar_url'],
      role: UserRoleExtension.fromString(json['role']),
      centerId: json['center_id'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'avatar_url': avatarUrl,
    'role': role.value,
    'center_id': centerId,
    'created_at': createdAt.toIso8601String(),
  };

  UserModel copyWith({
    String? name,
    String? avatarUrl,
    UserRole? role,
    String? centerId,
  }) {
    return UserModel(
      id: id,
      email: email,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      centerId: centerId ?? this.centerId,
      createdAt: createdAt,
    );
  }

  /// Quick role-check helpers for use in UI or controllers
  bool get isAdmin => role.isAdmin;
  bool get isSuperAdmin => role.isSuperAdmin;
  bool get isRegularUser => role == UserRole.user;
}
