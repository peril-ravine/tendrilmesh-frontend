import '../../domain/models/user_role.dart';
import '../../domain/models/permission.dart';
import '../../infrastructure/logger.dart';

/// Permission service for checking section access based on user role
class PermissionService {
  final Map<String, Permission> _permissions;

  PermissionService(this._permissions);

  /// Check if a section is accessible for a given role
  bool canAccessSection(String sectionName, UserRole? role) {
    final permission = _permissions[sectionName];
    if (permission == null) {
      // Default: deny access if permission not defined
      return false;
    }
    if (role == null) {
      // Deny access if user is not authenticated
      return false;
    }
    return permission.isAllowedForRole(role);
  }

  /// Get all sections accessible for a given role
  List<String> getAccessibleSections(UserRole role) {
    return _permissions.entries
        .where((entry) => entry.value.isAllowedForRole(role))
        .map((entry) => entry.key)
        .toList();
  }

  /// Load permissions from site configuration
  factory PermissionService.fromSiteConfig(Map<String, dynamic> siteConfig) {
    final Map<String, dynamic>? dashboardApps =
        siteConfig['apps'] as Map<String, dynamic>?;
    final permissions = <String, Permission>{};

    if (dashboardApps != null) {
      dashboardApps.forEach((appName, appData) {
        if (appData is Map<String, dynamic>) {
          final appPermissions = appData['permissions'] as List<dynamic>?;
          if (appPermissions != null) {
            permissions[appName] = Permission(
              name: appName,
              description: '$appName section access',
              allowedRoles: appPermissions
                  .map((role) => UserRole.fromString(role as String))
                  .toList(),
            );
          }
        }
      });
    }

    return PermissionService(permissions);
  }
}
