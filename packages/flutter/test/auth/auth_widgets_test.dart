import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'fake_adapter.dart';

Widget _host(Widget child) =>
    Directionality(textDirection: TextDirection.ltr, child: child);

const _guard = RefractionAuthGuard(
  fallback: Text('wait'),
  unauthorized: Text('no'),
  roles: ['admin'],
  child: Text('secret'),
);

class _SignsInAtOnce extends StatefulWidget {
  const _SignsInAtOnce();

  @override
  State<_SignsInAtOnce> createState() => _SignsInAtOnceState();
}

class _SignsInAtOnceState extends State<_SignsInAtOnce> {
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = useAuth(context);
    if (_asked) return;
    _asked = true;
    auth.signIn('a@b.c', 'p');
  }

  @override
  Widget build(BuildContext context) =>
      Text(RefractionAuthProvider.of(context).user?.uid ?? 'out');
}

Widget _app(FakeAdapter adapter, String redirectTo) => RefractionAuthProvider(
  adapter: adapter,
  child: MaterialApp(
    routes: {
      '/': (_) => RefractionAuthGuard(
        redirectTo: redirectTo,
        child: const Text('home'),
      ),
      '/login': (_) => const RefractionAuthGuard(
        redirectTo: '/login',
        child: Text('private'),
      ),
    },
  ),
);

void main() {
  testWidgets('the guard follows loading, roles and sign out', (tester) async {
    final adapter = FakeAdapter();
    await tester.pumpWidget(
      _host(RefractionAuthProvider(adapter: adapter, child: _guard)),
    );
    expect(find.text('wait'), findsOneWidget);
    adapter.emit(user('s'));
    await tester.pumpAndSettle();
    expect(find.text('no'), findsOneWidget);
    adapter.emit(user('a', ['admin']));
    await tester.pumpAndSettle();
    expect(find.text('secret'), findsOneWidget);
    adapter.emit(null);
    await tester.pumpAndSettle();
    expect(find.text('wait'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(adapter.stops, 1);
  });

  testWidgets('without slots or roles the guard shows nothing or the child', (
    tester,
  ) async {
    final adapter = FakeAdapter();
    Widget tree(List<String>? roles) => _host(
      RefractionAuthProvider(
        adapter: adapter,
        child: RefractionAuthGuard(roles: roles, child: const Text('secret')),
      ),
    );
    await tester.pumpWidget(tree(null));
    expect(find.byType(Text), findsNothing);
    adapter.emit(user('s'));
    await tester.pumpAndSettle();
    expect(find.text('secret'), findsOneWidget);
    await tester.pumpWidget(tree(const []));
    expect(find.text('secret'), findsOneWidget);
    await tester.pumpWidget(tree(const ['admin']));
    expect(find.byType(Text), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('test mode needs no adapter and starts signed out', (
    tester,
  ) async {
    late RefractionAuthContextValue auth;
    await tester.pumpWidget(
      _host(
        RefractionAuthProvider(
          testMode: true,
          child: Builder(
            builder: (context) {
              auth = RefractionAuthProvider.of(context);
              return Text(auth.user?.uid ?? 'out');
            },
          ),
        ),
      ),
    );
    expect(auth.isLoading, isFalse);
    expect(auth.isAuthenticated, isFalse);
    await auth.signInWithOAuth('google');
    await tester.pumpAndSettle();
    expect(find.text('mock-oauth'), findsOneWidget);
    expect(await auth.getToken(), 'mock-token-mock-oauth');
    await auth.resetPassword('a@b.c');
    await auth.signUp('n@b.c', 'p', 'Nia');
    await auth.signOut();
    await tester.pumpAndSettle();
    expect(find.text('out'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a change reported during a build does not throw', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const RefractionAuthProvider(testMode: true, child: _SignsInAtOnce()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('mock-a@b.c'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a provider needs an adapter outside test mode', (tester) async {
    await tester.pumpWidget(const RefractionAuthProvider(child: SizedBox()));
    expect(tester.takeException(), isStateError);
  });

  testWidgets('useAuth needs a provider', (tester) async {
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          useAuth(context);
          return const SizedBox();
        },
      ),
    );
    expect(tester.takeException(), isStateError);
  });

  testWidgets('redirects when nobody is signed in, but not onto itself', (
    tester,
  ) async {
    final adapter = FakeAdapter();
    await tester.pumpWidget(_app(adapter, '/login'));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
    adapter.emit(null);
    await tester.pumpAndSettle();
    expect(find.text('home'), findsNothing);
    expect(navigator.canPop(), isFalse);
    adapter.emit(user('a'));
    await tester.pumpAndSettle();
    expect(find.text('private'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a signed in user is not redirected', (tester) async {
    final adapter = FakeAdapter();
    await tester.pumpWidget(_app(adapter, '/login'));
    adapter.emit(user('a'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
