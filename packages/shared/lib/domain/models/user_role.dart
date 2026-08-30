/// User role enumeration
enum UserRole {
  user,
  admin,
  superAdmin;

  static UserRole fromString(String role) {
    // Strip out underscores, dots, and force lowercase
    final sanitized = role.toLowerCase().replaceAll('_', '').replaceAll('userrole.', '');
    
    switch (sanitized) {
      case 'admin':
        return UserRole.admin;
      case 'superadmin':
        return UserRole.superAdmin;
      default:
        return UserRole.user;
    }
  }

  String toStringValue() {
    switch (this) {
      case UserRole.admin:
        return 'admin';
      case UserRole.superAdmin:
        return 'superAdmin';
      default:
        return 'user';
    }
  }

  bool canAccessAdminFeatures() {
    return this == UserRole.admin || this == UserRole.superAdmin;
  }

  bool canAccessSuperAdminFeatures() {
    return this == UserRole.superAdmin;
  }
}
