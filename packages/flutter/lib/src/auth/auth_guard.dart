/// Shows content only to someone who is signed in.
library;

import 'package:flutter/widgets.dart';

import 'auth_provider.dart';
import 'rbac.dart';

/// Wraps content that needs a signed in user, and optionally a role.
///
/// While auth loads, and when nobody is signed in, it shows [fallback].
class RefractionAuthGuard extends StatefulWidget {
  const RefractionAuthGuard({
    super.key,
    required this.child,
    this.fallback,
    this.redirectTo,
    this.roles,
    this.unauthorized,
  });

  final Widget child;

  /// What shows while auth loads or when nobody is signed in.
  final Widget? fallback;

  /// The named route to go to when nobody is signed in. It takes the place of
  /// the current route. An app without named routes leaves it out and
  /// navigates from [fallback].
  final String? redirectTo;

  /// The user needs at least one of these roles.
  final List<String>? roles;

  /// What shows when the user has none of [roles].
  final Widget? unauthorized;

  @override
  State<RefractionAuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<RefractionAuthGuard> {
  // The route already asked for, so that one sign out redirects once.
  String? _redirected;

  void _redirect(String to) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = RefractionAuthProvider.of(context);
      if (auth.isLoading || auth.isAuthenticated) return;
      // The route it points to may be guarded too: going there again would
      // never end.
      if (ModalRoute.of(context)?.settings.name == to) return;
      Navigator.maybeOf(context)?.pushReplacementNamed(to);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = RefractionAuthProvider.of(context);
    final to = !auth.isLoading && !auth.isAuthenticated
        ? widget.redirectTo
        : null;
    if (to != _redirected) {
      _redirected = to;
      if (to != null) _redirect(to);
    }

    if (auth.isLoading || !auth.isAuthenticated) {
      return widget.fallback ?? const SizedBox.shrink();
    }
    final roles = widget.roles;
    if (roles != null && roles.isNotEmpty && !hasAnyRole(auth.user, roles)) {
      return widget.unauthorized ?? const SizedBox.shrink();
    }
    return widget.child;
  }
}
