import 'user_role.dart';

/// Permission model for role-based access control
class Permission {
  final String name;
  final String description;
  final List<UserRole> allowedRoles;

  Permission({
    required this.name,
    required this.description,
    required this.allowedRoles,
  });

  factory Permission.fromJson(Map<String, dynamic> json) {
    return Permission(
      name: json['name'] as String,
      description: json['description'] as String,
      allowedRoles: (json['allowedRoles'] as List<dynamic>)
          .map((role) => UserRole.fromString(role as String))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'allowedRoles': allowedRoles.map((role) => role.toStringValue()).toList(),
    };
  }

  bool isAllowedForRole(UserRole role) {
    // Compare string representations to bypass Dart's mixed-import type isolation
    return allowedRoles.any((allowed) => allowed.toStringValue() == role.toStringValue());
  }
}
