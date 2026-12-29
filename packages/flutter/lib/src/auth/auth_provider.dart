/// Hands one auth instance to the widgets below.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import 'auth_machine.dart';
import 'mock_adapter.dart';
import 'types.dart';

/// What a widget reads from [RefractionAuthProvider]: who is signed in, and the actions.
class RefractionAuthContextValue {
  RefractionAuthContextValue._(this._auth, RefractionAuthState state)
    : user = state.user,
      isLoading = state.status == RefractionAuthStatus.loading,
      isAuthenticated = state.status == RefractionAuthStatus.authenticated;

  final RefractionAuthAPI _auth;
  final RefractionUser? user;
  final bool isLoading;
  final bool isAuthenticated;

  Future<RefractionUser> signIn(String email, String password) =>
      _auth.signIn(email, password);
  Future<RefractionUser> signInWithOAuth(RefractionOAuthProvider provider) =>
      _auth.signInWithOAuth(provider);
  Future<RefractionUser> signUp(
    String email,
    String password,
    String displayName,
  ) => _auth.signUp(email, password, displayName);
  Future<void> signOut() => _auth.signOut();
  Future<void> resetPassword(String email) => _auth.resetPassword(email);
  Future<String?> getToken() => _auth.getToken();
}

/// Puts auth in the tree. The app gives it an [RefractionAuthAdapter].
///
/// In [testMode] the adapter may be left out. Users are then kept in memory,
/// starting with [testUser] or signed out.
///
/// The settings are read once, when the provider is first built. Give it a new
/// key to read them again.
///
/// ```dart
/// RefractionAuthProvider(adapter: myAdapter, child: const App())
/// ...
/// RefractionAuthProvider.of(context).signOut();
/// ```
class RefractionAuthProvider extends StatefulWidget {
  const RefractionAuthProvider({
    super.key,
    this.adapter,
    this.tokenRefreshInterval = 50,
    this.testMode = false,
    this.testUser,
    required this.child,
  });

  final RefractionAuthAdapter? adapter;

  /// How often the token is refreshed, in minutes.
  final num tokenRefreshInterval;

  final bool testMode;
  final RefractionUser? testUser;
  final Widget child;

  /// The auth above [context]. Throws without an [RefractionAuthProvider].
  static RefractionAuthContextValue of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_AuthScope>();
    if (scope == null) {
      throw StateError(
        'useAuth must be used within an <RefractionAuthProvider>',
      );
    }
    return scope.value;
  }

  @override
  State<RefractionAuthProvider> createState() => _AuthProviderState();
}

/// The same as [RefractionAuthProvider.of], under the name the web package uses.
RefractionAuthContextValue useAuth(BuildContext context) =>
    RefractionAuthProvider.of(context);

class _AuthProviderState extends State<RefractionAuthProvider> {
  late final RefractionAuthAPI _auth;
  late RefractionAuthContextValue _value;
  late final void Function() _unsubscribe;

  @override
  void initState() {
    super.initState();
    var adapter = widget.adapter;
    if (adapter == null) {
      if (!widget.testMode) {
        throw StateError(
          '[refraction-ui] You must provide an `adapter` to RefractionAuthProvider.',
        );
      }
      adapter = createMockAdapter(widget.testUser);
    }
    _auth = createAuth(
      adapter,
      tokenRefreshInterval: widget.tokenRefreshInterval,
      testMode: widget.testMode,
      testUser: widget.testUser,
    );
    _value = RefractionAuthContextValue._(_auth, _auth.getState());
    // An adapter may report a change while a widget is being built, so it is
    // applied in a microtask.
    _unsubscribe = _auth.subscribe((_) => scheduleMicrotask(_apply));
  }

  void _apply() {
    if (!mounted) return;
    setState(
      () => _value = RefractionAuthContextValue._(_auth, _auth.getState()),
    );
  }

  @override
  void dispose() {
    _unsubscribe();
    _auth.destroy();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _AuthScope(value: _value, child: widget.child);
}

class _AuthScope extends InheritedWidget {
  const _AuthScope({required this.value, required super.child});

  final RefractionAuthContextValue value;

  @override
  bool updateShouldNotify(_AuthScope oldWidget) =>
      !identical(value.user, oldWidget.value.user) ||
      value.isLoading != oldWidget.value.isLoading ||
      value.isAuthenticated != oldWidget.value.isAuthenticated;
}
