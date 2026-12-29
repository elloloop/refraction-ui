/// An adapter for tests and development. It keeps the user in memory.
library;

import 'types.dart';

/// Makes a mock adapter, signed in as [initialUser] when one is given.
RefractionAuthAdapter createMockAdapter([RefractionUser? initialUser]) =>
    _MockAdapter(initialUser);

class _MockAdapter implements RefractionAuthAdapter {
  _MockAdapter(this._user);

  RefractionUser? _user;
  final Set<void Function(RefractionUser?)> _listeners = {};

  void _notify() {
    for (final fn in _listeners.toList()) {
      if (_listeners.contains(fn)) fn(_user);
    }
  }

  RefractionUser _become(String uid, String email, String displayName) {
    final user = RefractionUser(
      uid: uid,
      email: email,
      displayName: displayName,
      photoURL: null,
      roles: const ['student'],
    );
    _user = user;
    _notify();
    return user;
  }

  @override
  Future<RefractionUser> signIn(String email, String password) async =>
      _become('mock-$email', email, email.split('@').first);

  @override
  Future<RefractionUser> signInWithOAuth(
    RefractionOAuthProvider provider,
  ) async => _become('mock-oauth', 'oauth@example.com', 'OAuth User');

  @override
  Future<RefractionUser> signUp(
    String email,
    String password,
    String displayName,
  ) async => _become('mock-$email', email, displayName);

  @override
  Future<void> signOut() async {
    _user = null;
    _notify();
  }

  @override
  Future<void> resetPassword(String email) async {}

  @override
  Future<String?> getToken() async {
    final user = _user;
    return user == null ? null : 'mock-token-${user.uid}';
  }

  @override
  void Function() onAuthStateChange(
    void Function(RefractionUser? user) callback,
  ) {
    _listeners.add(callback);
    callback(_user);
    return () => _listeners.remove(callback);
  }
}
