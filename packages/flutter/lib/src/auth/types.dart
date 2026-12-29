/// The types of the auth module.
library;

/// A signed in person, whatever the provider.
class RefractionUser {
  const RefractionUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.photoURL,
    required this.roles,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoURL;
  final List<String> roles;
}

/// Whether someone is signed in, or that this is not known yet.
enum RefractionAuthStatus { loading, authenticated, unauthenticated }

/// The user and the status at one moment.
class RefractionAuthState {
  const RefractionAuthState({required this.user, required this.status});

  final RefractionUser? user;
  final RefractionAuthStatus status;
}

/// The name of an OAuth provider.
typedef RefractionOAuthProvider = String;

/// What the app implements for its auth provider.
///
/// The adapter owns the tokens. This module never writes one anywhere.
abstract interface class RefractionAuthAdapter {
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

  /// Calls [callback] on every change. Returns the function that stops it.
  void Function() onAuthStateChange(
    void Function(RefractionUser? user) callback,
  );
}

/// The settings of an auth instance.
class RefractionAuthConfig {
  const RefractionAuthConfig({
    required this.adapter,
    this.tokenRefreshInterval = 50,
    this.testMode = false,
    this.testUser,
  });

  /// The adapter for your auth provider.
  final RefractionAuthAdapter adapter;

  /// How often the token is refreshed, in minutes.
  final num tokenRefreshInterval;

  /// Turns on test mode with a mock user.
  final bool testMode;

  /// The mock user for test mode.
  final RefractionUser? testUser;
}
