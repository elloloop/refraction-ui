import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'fake_adapter.dart';

void main() {
  final admin = user('a', ['admin']);
  final reviewer = user('r', ['reviewer']);
  final student = user('s');

  test('role checks', () {
    expect(hasRole(null, 'admin'), isFalse);
    expect(hasRole(admin, 'admin'), isTrue);
    expect(hasAnyRole(null, ['admin']), isFalse);
    expect(hasAnyRole(student, ['admin', 'student']), isTrue);
    expect(hasAllRoles(null, []), isFalse);
    expect(hasAllRoles(student, ['student']), isTrue);
    expect(hasAllRoles(student, ['student', 'admin']), isFalse);
    expect(canAccessAdmin(admin), isTrue);
    expect(canAccessAdmin(reviewer), isFalse);
    expect(canAccessReviewer(reviewer), isTrue);
    expect(canAccessReviewer(student), isFalse);
  });

  test('the portal follows the highest role', () {
    expect(getDefaultPortal(['student', 'admin']), '/admin');
    expect(getDefaultPortal(['reviewer']), '/reviewer');
    expect(getDefaultPortal(['parent']), '/parent');
    expect(getDefaultPortal(['student']), '/student');
    expect(getDefaultPortal([]), '/');
  });

  test('assignable roles', () {
    expect(getAssignableRoles(null), isEmpty);
    expect(getAssignableRoles(admin), [
      'admin',
      'reviewer',
      'parent',
      'student',
    ]);
    expect(getAssignableRoles(reviewer), ['student']);
    expect(getAssignableRoles(student), isEmpty);
  });
}
