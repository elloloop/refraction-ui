/// Role checks.
library;

import 'types.dart';

/// Whether [user] has [role].
bool hasRole(RefractionUser? user, String role) =>
    user?.roles.contains(role) ?? false;

/// Whether [user] has at least one of [roles].
bool hasAnyRole(RefractionUser? user, List<String> roles) =>
    user != null && roles.any(user.roles.contains);

/// Whether [user] has every one of [roles].
bool hasAllRoles(RefractionUser? user, List<String> roles) =>
    user != null && roles.every(user.roles.contains);

/// Whether [user] is an admin.
bool canAccessAdmin(RefractionUser? user) => hasRole(user, 'admin');

/// Whether [user] is an admin or a reviewer.
bool canAccessReviewer(RefractionUser? user) =>
    hasAnyRole(user, ['admin', 'reviewer']);

/// The start page for the highest of [roles].
String getDefaultPortal(List<String> roles) {
  for (final role in ['admin', 'reviewer', 'parent', 'student']) {
    if (roles.contains(role)) return '/$role';
  }
  return '/';
}

/// The roles that [user] may give to others.
List<String> getAssignableRoles(RefractionUser? user) {
  if (hasRole(user, 'admin')) {
    return ['admin', 'reviewer', 'parent', 'student'];
  }
  if (hasRole(user, 'reviewer')) return ['student'];
  return [];
}
