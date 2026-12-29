/// The auth state machine, with no widgets.
library;

import 'dart:async';

import 'types.dart';

/// One auth instance, made by [createAuth].
abstract interface class RefractionAuthAPI {
  RefractionAuthState getState();
  Future<RefractionUser> signIn(String email, String password);
  Future<RefractionUser> signInWithOAuth(RefractionOAuthProvider provider);
  Future<RefractionUser> signUp(
    String email,
    String password,
    String displayName,
  );
  Future<void> signOut();
  Future<void> resetPassword(String email);
  Future<String?> getToken();

  /// Calls [fn] on every change. Returns the function that stops it.
  void Function() subscribe(void Function(RefractionAuthState state) fn);

  /// Drops every subscriber, stops listening and stops the token refresh.
  void destroy();
}

/// Makes an auth instance on top of [adapter].
///
/// [tokenRefreshInterval] is in minutes. With [testMode] and a [testUser] the
/// instance starts signed in as that user and does not listen to the adapter.
RefractionAuthAPI createAuth(
  RefractionAuthAdapter adapter, {
  num tokenRefreshInterval = 50,
  bool testMode = false,
  RefractionUser? testUser,
}) => _Auth(adapter, tokenRefreshInterval, testMode ? testUser : null);

class _Auth implements RefractionAuthAPI {
  _Auth(this._adapter, this._refreshMinutes, this._fixedUser) {
    final fixed = _fixedUser;
    if (fixed != null) {
      _setUser(fixed);
    } else {
      _connect();
    }
  }

  final RefractionAuthAdapter _adapter;
  final num _refreshMinutes;
  final RefractionUser? _fixedUser;
  final Set<void Function(RefractionAuthState)> _listeners = {};
  RefractionAuthState _state = const RefractionAuthState(
    user: null,
    status: RefractionAuthStatus.loading,
  );
  void Function()? _unsubscribe;
  Timer? _refresh;

  void _setUser(RefractionUser? user) {
    _state = RefractionAuthState(
      user: user,
      status: user != null
          ? RefractionAuthStatus.authenticated
          : RefractionAuthStatus.unauthenticated,
    );
    // A copy, so that a listener may subscribe or unsubscribe.
    for (final fn in _listeners.toList()) {
      if (_listeners.contains(fn)) fn(_state);
    }
  }

  void _startTokenRefresh() {
    _stopTokenRefresh();
    final millis = (_refreshMinutes * 60 * 1000).round();
    _refresh = Timer.periodic(
      Duration(milliseconds: millis < 1 ? 1 : millis),
      (_) => _refreshToken(),
    );
  }

  void _stopTokenRefresh() {
    _refresh?.cancel();
    _refresh = null;
  }

  Future<void> _refreshToken() async {
    try {
      await _adapter.getToken();
    } catch (_) {
      // As on the web: a failed refresh is tried again at the next tick.
    }
  }

  // Also runs after `destroy`, for whoever subscribes again.
  void _connect() {
    if (_fixedUser != null || _unsubscribe != null) return;
    _unsubscribe = _adapter.onAuthStateChange((user) {
      _setUser(user);
      if (user != null) {
        _startTokenRefresh();
      } else {
        _stopTokenRefresh();
      }
    });
  }

  RefractionUser _signedIn(RefractionUser user) {
    _setUser(user);
    _startTokenRefresh();
    return user;
  }

  @override
  RefractionAuthState getState() => _state;

  @override
  Future<RefractionUser> signIn(String email, String password) async =>
      _signedIn(await _adapter.signIn(email, password));

  @override
  Future<RefractionUser> signInWithOAuth(
    RefractionOAuthProvider provider,
  ) async => _signedIn(await _adapter.signInWithOAuth(provider));

  @override
  Future<RefractionUser> signUp(
    String email,
    String password,
    String displayName,
  ) async => _signedIn(await _adapter.signUp(email, password, displayName));

  @override
  Future<void> signOut() async {
    await _adapter.signOut();
    _stopTokenRefresh();
    _setUser(null);
  }

  @override
  Future<void> resetPassword(String email) => _adapter.resetPassword(email);

  @override
  Future<String?> getToken() => _adapter.getToken();

  @override
  void Function() subscribe(void Function(RefractionAuthState state) fn) {
    _listeners.add(fn);
    _connect();
    return () => _listeners.remove(fn);
  }

  @override
  void destroy() {
    _listeners.clear();
    _unsubscribe?.call();
    _unsubscribe = null;
    _stopTokenRefresh();
  }
}
