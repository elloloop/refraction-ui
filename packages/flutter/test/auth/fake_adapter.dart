import 'package:refraction_ui/refraction_ui.dart';

RefractionUser user(String uid, [List<String> roles = const ['student']]) =>
    RefractionUser(
      uid: uid,
      email: '$uid@example.com',
      displayName: uid,
      photoURL: null,
      roles: roles,
    );

/// An adapter the test drives by hand.
class FakeAdapter implements RefractionAuthAdapter {
  void Function(RefractionUser?)? callback;
  int listens = 0;
  int stops = 0;
  int tokenCalls = 0;
  final List<String> calls = [];
  Object? failure;
  Object? tokenFailure;

  void emit(RefractionUser? value) => callback?.call(value);

  Future<RefractionUser> _sign(String call, String uid) async {
    calls.add(call);
    if (failure != null) throw failure!;
    return user(uid);
  }

  @override
  Future<RefractionUser> signIn(String email, String password) =>
      _sign('signIn', 'in');

  @override
  Future<RefractionUser> signInWithOAuth(RefractionOAuthProvider provider) =>
      _sign('oauth $provider', 'oauth');

  @override
  Future<RefractionUser> signUp(
    String email,
    String password,
    String displayName,
  ) => _sign('signUp', 'up');

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    if (failure != null) throw failure!;
  }

  @override
  Future<void> resetPassword(String email) async => calls.add('reset');

  @override
  Future<String?> getToken() async {
    tokenCalls++;
    if (tokenFailure != null) throw tokenFailure!;
    return 'token';
  }

  @override
  void Function() onAuthStateChange(void Function(RefractionUser? user) value) {
    listens++;
    callback = value;
    return () {
      stops++;
      callback = null;
    };
  }
}
