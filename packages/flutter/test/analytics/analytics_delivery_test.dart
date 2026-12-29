import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart' hide createMockSink;
import 'package:refraction_ui/src/telemetry/app_data_dir_io.dart';

class _Transport implements HttpTransport {
  final List<Map<String, Object?>> posts = <Map<String, Object?>>[];
  final List<Map<String, Object?>> beacons = <Map<String, Object?>>[];

  @override
  Future<int> post({
    required String url,
    required Map<String, String> headers,
    required String body,
  }) async {
    posts.add(jsonDecode(body) as Map<String, Object?>);
    return 200;
  }

  @override
  bool beacon({required String url, required String body}) {
    beacons.add(jsonDecode(body) as Map<String, Object?>);
    return true;
  }
}

class _Sink extends MockSink {
  _Sink(String name, this.answer) : super(name: name);

  final Future<void> Function() answer;

  @override
  Future<void> deliver(
    List<AnalyticsEvent> batch,
    SinkDeliverContext ctx,
  ) async {
    super.deliver(batch, ctx);
    await answer();
  }
}

class _NoJson {
  final String email = 'pat@example.com';

  @override
  String toString() => email;
}

enum _Plan { pro }

Analytics _analytics({
  String env = 'development',
  List<AnalyticsSink> sinks = const <AnalyticsSink>[],
  HttpTransport? transport,
  int Function()? now,
}) => createAnalytics(
  AnalyticsConfig(
    app: 'app',
    env: env,
    endpoint: transport == null ? null : 'https://c.test',
    httpTransport: transport,
    now: now,
    sinks: sinks,
    session: SessionConfig(storage: createMemoryStorage()),
    identity: IdentityConfig(storage: createMemoryStorage()),
    consent: const ConsentConfig(granted: <String>['analytics']),
  ),
);

Map<String, Object?> _first(Map<String, Object?> body) =>
    (body['batch']! as List<Object?>).first! as Map<String, Object?>;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('values JSON cannot carry do not lose the batch', () async {
    final transport = _Transport();
    final loop = <String, Object?>{};
    loop['self'] = loop;
    final analytics = _analytics(env: 'production', transport: transport);
    analytics.track('e', <String, Object?>{
      'at': DateTime.utc(2026, 1, 2),
      'plan': _Plan.pro,
      'bad': double.nan,
      'object': _NoJson(),
      'tags': <String>{'a'},
      'loop': loop,
    }, CallOptions(context: <String, Object?>{'since': DateTime.utc(2026)}));
    await analytics.flush();

    final event = _first(transport.posts.single);
    expect(event['properties'], <String, Object?>{
      'at': '2026-01-02T00:00:00.000Z',
      'plan': 'pro',
      'bad': null,
      'object': null,
      'tags': <Object?>['a'],
      'loop': <String, Object?>{'self': null},
    });
    expect((event['context']! as Map)['since'], '2026-01-01T00:00:00.000Z');
  });

  test('timestamps and sentAt come from the configured clock', () async {
    final transport = _Transport();
    final analytics = _analytics(
      env: 'production',
      transport: transport,
      now: () => 0,
    );
    analytics.track('e');
    await analytics.flush();
    expect(_first(transport.posts.single)['timestamp'], startsWith('1970-'));
    expect(transport.posts.single['sentAt'], startsWith('1970-'));
  });

  test('session properties are redacted like any other', () async {
    final sink = createMockAnalyticsSink();
    final analytics = _analytics(sinks: <AnalyticsSink>[sink]);
    analytics.session.set(<String, Object?>{'email': 'pat@example.com'});
    analytics.track('e');
    expect(sink.events.single.properties, <String, Object?>{
      'email': '[REDACTED]',
    });
  });

  test('a slow or failing sink holds up no other', () async {
    final never = Completer<void>();
    final slow = _Sink('slow', () => never.future);
    final broken = _Sink('broken', () async => throw StateError('no'));
    final last = createMockAnalyticsSink(name: 'last');
    final analytics = _analytics(sinks: <AnalyticsSink>[slow, broken, last]);
    analytics.track('e');
    expect(last.events, hasLength(1));
    never.complete();
    await analytics.flush();
  });

  testWidgets('what waits in prod leaves when the app is hidden', (
    tester,
  ) async {
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final transport = _Transport();
    // Made outside the fake clock: the batch timer runs as long as the app.
    final analytics = (await tester.runAsync(
      () async => _analytics(env: 'production', transport: transport),
    ))!;
    analytics.track('e');
    expect(transport.beacons, isEmpty);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(_first(transport.beacons.single)['event'], 'e');
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets('the provider hands the analytics and its scope down', (
    tester,
  ) async {
    final sink = createMockAnalyticsSink();
    final analytics = _analytics(sinks: <AnalyticsSink>[sink]);
    await tester.pumpWidget(
      AnalyticsProvider(
        analytics: analytics,
        child: Builder(
          builder: (context) {
            AnalyticsProvider.of(
              context,
              scope: <String, Object?>{'screen': 'home'},
            ).track('built');
            return const SizedBox();
          },
        ),
      ),
    );
    expect(sink.events.single.context.extra, <String, Object?>{
      'screen': 'home',
    });

    await tester.pumpWidget(
      Builder(
        builder: (context) {
          expect(AnalyticsProvider.of(context).enabled, isFalse);
          return const SizedBox();
        },
      ),
    );
  });

  test('a campaign query with a broken escape does not throw', () {
    expect(
      campaignFingerprint('?utm_source=%zz&utm_source=b'),
      'utm_source=%zz',
    );
  });

  group('files', () {
    late Directory folder;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('rfx_analytics');
      debugAppDataRoot = folder;
    });

    tearDown(() {
      debugAppDataRoot = null;
      folder.deleteSync(recursive: true);
    });

    test('the anonymous id survives the session writing the same file', () {
      final sink = createMockAnalyticsSink();
      createAnalytics(
        AnalyticsConfig(app: 'app', env: 'development', sinks: [sink]),
      ).track('e');

      final file = File('${folder.path}/refraction_ui_analytics/store.json');
      final stored = jsonDecode(file.readAsStringSync()) as Map;
      expect(stored['rfx:analytics:anon'], isA<String>());
      expect(stored['rfx:analytics:session'], isA<String>());
    });

    test('telemetry keeps its records in the same data folder', () {
      resolveDurableStore().write('k', 'v');
      expect(
        File('${folder.path}/refraction_ui_telemetry/k.ndjson')
            .readAsStringSync(),
        'v',
      );
    });
  });

  test('the data folder is the app’s own on every platform', () {
    String? path(String os, String temp, [Map<String, String>? env]) =>
        appDataPath(
          os: os,
          environment: env ?? <String, String>{'HOME': '/home/u'},
          temp: temp,
          executable: '/opt/x/notes',
        );
    expect(
      path('android', '/data/user/0/a.b/code_cache'),
      '/data/user/0/a.b/files',
    );
    expect(path('ios', '/c/App/tmp/'), '/c/App/Library/Application Support');
    expect(path('macos', '/t'), '/home/u/Library/Application Support/notes');
    expect(path('linux', '/tmp'), '/home/u/.local/share/notes');
    expect(
      path('windows', r'C:\t', <String, String>{'LOCALAPPDATA': r'C:\L'}),
      r'C:\L/notes',
    );
    expect(path('linux', '/tmp', <String, String>{}), isNull);
  });
}
