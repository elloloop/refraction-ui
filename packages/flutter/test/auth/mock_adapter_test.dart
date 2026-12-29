import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'fake_adapter.dart';

void main() {
  test('keeps the user in memory and reports changes', () async {
    final adapter = createMockAdapter();
    final seen = <String?>[];
    final stop = adapter.onAuthStateChange((u) => seen.add(u?.uid));
    expect(await adapter.getToken(), isNull);
    expect((await adapter.signIn('a@b.c', 'p')).displayName, 'a');
    expect(await adapter.getToken(), 'mock-token-mock-a@b.c');
    await adapter.signInWithOAuth('google');
    expect((await adapter.signUp('n@b.c', 'p', 'Nia')).displayName, 'Nia');
    await adapter.resetPassword('a@b.c');
    await adapter.signOut();
    stop();
    await adapter.signIn('z@b.c', 'p');
    expect(seen, [null, 'mock-a@b.c', 'mock-oauth', 'mock-n@b.c', null]);
  });

  test('starts with the given user', () async {
    expect(await createMockAdapter(user('a')).getToken(), 'mock-token-a');
  });
}
