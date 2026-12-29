import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'fake_adapter.dart';

void main() {
  test('loads until the adapter reports, then tells subscribers', () {
    final adapter = FakeAdapter();
    final auth = createAuth(adapter);
    final seen = <RefractionAuthStatus>[];
    final stop = auth.subscribe((state) => seen.add(state.status));
    expect(auth.getState().status, RefractionAuthStatus.loading);
    adapter.emit(user('a'));
    adapter.emit(null);
    stop();
    adapter.emit(user('b'));
    expect(seen, [
      RefractionAuthStatus.authenticated,
      RefractionAuthStatus.unauthenticated,
    ]);
    expect(auth.getState().user?.uid, 'b');
    expect(adapter.listens, 1);
  });

  test('test mode with a user never listens to the adapter', () {
    final adapter = FakeAdapter();
    final auth = createAuth(adapter, testMode: true, testUser: user('t'));
    auth.subscribe((_) {});
    expect(auth.getState().user?.uid, 't');
    expect(adapter.listens, 0);
  });

  test('a test user outside test mode is ignored', () {
    final adapter = FakeAdapter();
    final auth = createAuth(adapter, testUser: user('t'));
    expect(auth.getState().status, RefractionAuthStatus.loading);
    expect(adapter.listens, 1);
  });

  test('every action goes to the adapter and sets the state', () async {
    final adapter = FakeAdapter();
    final auth = createAuth(adapter);
    await auth.signIn('e', 'p');
    expect(auth.getState().user?.uid, 'in');
    await auth.signInWithOAuth('google');
    expect(auth.getState().user?.uid, 'oauth');
    await auth.signUp('e', 'p', 'n');
    expect(auth.getState().user?.uid, 'up');
    await auth.resetPassword('e');
    expect(auth.getState().user?.uid, 'up');
    expect(await auth.getToken(), 'token');
    await auth.signOut();
    expect(auth.getState().status, RefractionAuthStatus.unauthenticated);
    expect(adapter.calls, [
      'signIn',
      'oauth google',
      'signUp',
      'reset',
      'signOut',
    ]);
    auth.destroy();
  });

  test('an adapter error reaches the caller and keeps the state', () async {
    final adapter = FakeAdapter();
    final auth = createAuth(adapter);
    adapter.emit(user('a'));
    adapter.failure = StateError('no');
    await expectLater(auth.signIn('e', 'p'), throwsStateError);
    await expectLater(auth.signOut(), throwsStateError);
    expect(auth.getState().user?.uid, 'a');
    auth.destroy();
  });

  test('refreshes the token while signed in, also after a failure', () {
    fakeAsync((time) {
      final adapter = FakeAdapter()..tokenFailure = StateError('offline');
      final auth = createAuth(adapter, tokenRefreshInterval: 1);
      adapter.emit(user('a'));
      time.elapse(const Duration(minutes: 2));
      expect(adapter.tokenCalls, 2);
      adapter.emit(null);
      time.elapse(const Duration(minutes: 2));
      expect(adapter.tokenCalls, 2);
      auth.destroy();
    });
  });

  test('the default refresh is 50 minutes, and sign out stops it', () {
    fakeAsync((time) {
      final adapter = FakeAdapter();
      final auth = createAuth(adapter);
      auth.signIn('e', 'p');
      time.flushMicrotasks();
      time.elapse(const Duration(minutes: 50));
      expect(adapter.tokenCalls, 1);
      auth.signOut();
      time.flushMicrotasks();
      expect(time.periodicTimerCount, 0);
      auth.destroy();
    });
  });

  test('destroy stops everything, and subscribing listens again', () {
    fakeAsync((time) {
      final adapter = FakeAdapter();
      final auth = createAuth(adapter);
      var told = 0;
      auth.subscribe((_) => told++);
      adapter.emit(user('a'));
      auth.destroy();
      expect(adapter.stops, 1);
      expect(time.periodicTimerCount, 0);
      auth.subscribe((_) {});
      adapter.emit(null);
      expect(adapter.listens, 2);
      expect(told, 1);
    });
  });

  test('a listener may unsubscribe another while being told', () {
    final adapter = FakeAdapter();
    final auth = createAuth(adapter);
    var told = 0;
    late void Function() stopSecond;
    auth.subscribe((_) => stopSecond());
    stopSecond = auth.subscribe((_) => told++);
    adapter.emit(null);
    expect(told, 0);
  });
}
