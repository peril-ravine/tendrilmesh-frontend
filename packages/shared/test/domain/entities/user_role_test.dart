import 'package:tendrilmesh_shared/domain/models/user_role.dart';
import 'package:test/test.dart';

void main() {
  group('UserRole', () {
    test('should have correct string values', () {
      expect(UserRole.user.toStringValue(), 'user');
      expect(UserRole.admin.toStringValue(), 'admin');
      expect(UserRole.superAdmin.toStringValue(), 'superAdmin');
    });

    test('should parse from string correctly', () {
      expect(UserRole.fromString('user'), UserRole.user);
      expect(UserRole.fromString('admin'), UserRole.admin);
      expect(UserRole.fromString('super_admin'), UserRole.superAdmin);
    });

    test('should return user role for invalid string', () {
      expect(UserRole.fromString('invalid'), UserRole.user);
    });

    test('user should not have admin features', () {
      expect(UserRole.user.canAccessAdminFeatures(), isFalse);
      expect(UserRole.user.canAccessSuperAdminFeatures(), isFalse);
    });

    test('admin should have admin features but not super admin', () {
      expect(UserRole.admin.canAccessAdminFeatures(), isTrue);
      expect(UserRole.admin.canAccessSuperAdminFeatures(), isFalse);
    });

    test('super admin should have all features', () {
      expect(UserRole.superAdmin.canAccessAdminFeatures(), isTrue);
      expect(UserRole.superAdmin.canAccessSuperAdminFeatures(), isTrue);
    });
  });
}
