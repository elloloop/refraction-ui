import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

class _Hook implements LifecycleHook, LifecycleSubscription {
  void Function()? leave;

  @override
  LifecycleSubscription onExit(void Function() onExit) {
    leave = onExit;
    return this;
  }

  @override
  void cancel() => leave = null;
}

/// A collector that answers from [answers], then takes everything.
class _Receiver {
  final List<Map<String, Object?>> bodies = <Map<String, Object?>>[];
  final List<bool> keepalives = <bool>[];
  final List<Delivery> answers = <Delivery>[];

  Future<Delivery> deliver(
    String url,
    String body, {
    required bool keepalive,
  }) async {
    bodies.add(jsonDecode(body) as Map<String, Object?>);
    keepalives.add(keepalive);
    return answers.isEmpty ? const Delivery(taken: true) : answers.removeAt(0);
  }

  List<Map<String, Object?>> list(String kind) => <Map<String, Object?>>[
    for (final body in bodies)
      ...((body[kind] as List<Object?>?) ?? <Object?>[])
          .cast<Map<String, Object?>>(),
  ];
}

void main() {
  late _Receiver receiver;
  late _Hook hook;
  late List<String> warnings;

  Telemetry telemetry(FakeAsync async, {int? budget}) => createTelemetry(
    TelemetryConfig(
      app: 'svc',
      env: TelemetryEnv.production,
      endpoint: 'https://c.test/collect',
      release: '1.2.0',
      environment: 'prod',
      spans: const TelemetrySpans(serviceName: 'web'),
      collector: CollectorSeams(
        deliver: receiver.deliver,
        keepaliveBudget: budget,
      ),
      now: () => async.elapsed.inMilliseconds,
      warn: warnings.add,
    ),
    lifecycleHook: hook,
  );

  setUp(() {
    receiver = _Receiver();
    hook = _Hook();
    warnings = <String>[];
  });

  void run(void Function(FakeAsync async) body) => fakeAsync(body);

  test('nothing is sent without a release and an environment', () {
    final t = createTelemetry(
      TelemetryConfig(
        app: 'svc',
        env: TelemetryEnv.production,
        endpoint: 'https://c.test/collect',
        warn: warnings.add,
      ),
      lifecycleHook: hook,
    );
    expect(t.sinks, isEmpty);
    expect(warnings.single, contains('without `release`'));
  });

  test('sends a batch after five seconds in the web wire shape', () {
    run((async) {
      final t = telemetry(async);
      t.error('failed', <String, Object?>{'code_name': 'x'});
      t.exception(StateError('boom'));
      t.event('saved');
      async.elapse(const Duration(milliseconds: 4999));
      expect(receiver.bodies, isEmpty);
      async.elapse(const Duration(milliseconds: 1));

      final body = receiver.bodies.single;
      expect(body['meta'], <String, Object?>{
        'app': <String, Object?>{
          'name': 'svc',
          'version': '1.2.0',
          'environment': 'prod',
        },
        'sdk': <String, Object?>{
          'name': 'refraction-ui-telemetry',
          'version': '1',
        },
        // Only a browser has these to tell.
        if (kIsWeb) ...<String, Object?>{'page': isMap, 'browser': isMap},
      });
      expect(receiver.list('logs').single, <String, Object?>{
        'message': 'failed',
        'level': 'error',
        'context': <String, Object?>{'code_name': 'x'},
        'timestamp': '1970-01-01T00:00:00.000Z',
      });
      expect(receiver.list('exceptions').single['type'], 'StateError');
      expect(receiver.list('events').single['domain'], 'svc');
    });
  });

  test('a request carries twenty lines, the rest follow', () {
    run((async) {
      final t = telemetry(async);
      for (var i = 0; i < 25; i++) {
        t.event('e$i');
      }
      async.elapse(const Duration(seconds: 5));
      expect(receiver.list('events'), hasLength(20));
      async.elapse(const Duration(seconds: 5));
      expect(receiver.list('events'), hasLength(25));
    });
  });

  test('repeats are counted and names are limited', () {
    run((async) {
      final t = telemetry(async);
      for (var i = 0; i < 5; i++) {
        t.error('same');
      }
      for (var i = 0; i < 15; i++) {
        t.error('many', <String, Object?>{'n': i});
      }
      async.elapse(const Duration(minutes: 3));
      final same = receiver.list('logs').where((l) => l['message'] == 'same');
      expect(same, hasLength(2));
      expect((same.last['context']! as Map)['repeated'], '3');
      final many = receiver.list('logs').where((l) => l['message'] == 'many');
      expect(many, hasLength(11));
      expect((many.last['context']! as Map)['repeated'], '4');
    });
  });

  test('retries once, then drops, pauses and says so once', () {
    run((async) {
      receiver.answers.addAll(const <Delivery>[
        Delivery(taken: false, retryable: true),
        Delivery(taken: false, retryable: true),
      ]);
      final t = telemetry(async);
      t.event('a');
      async.elapse(const Duration(seconds: 7));
      expect(receiver.bodies, hasLength(2));
      expect(warnings.single, contains('could not be reached'));

      t.event('b');
      async.elapse(const Duration(seconds: 29));
      expect(receiver.bodies, hasLength(2));
      async.elapse(const Duration(seconds: 7));
      expect(receiver.list('events').map((e) => e['name']), <String>[
        'a',
        'a',
        'b',
        'diagnostics_dropped',
      ]);
    });
  });

  test('a refused request is not retried', () {
    run((async) {
      receiver.answers.add(const Delivery(taken: false));
      telemetry(async).event('a');
      async.elapse(const Duration(seconds: 20));
      expect(receiver.bodies, hasLength(1));
    });
  });

  test('leaving the app sends what waits at once', () {
    run((async) {
      final t = telemetry(async);
      t.error('closing');
      t.measure('load', 5);
      hook.leave!();
      async.flushMicrotasks();
      expect(receiver.list('logs').single['message'], 'closing');
      expect(receiver.list('measurements').single['values'], <String, Object?>{
        'duration_ms': 5,
      });
    });
  });

  test('a closing page shrinks a report to the keepalive budget', () {
    run((async) {
      final t = telemetry(async, budget: 600);
      for (var i = 0; i < 6; i++) {
        t.event('event $i', <String, Object?>{'pad': 'x' * 100});
      }
      hook.leave!();
      async.flushMicrotasks();
      expect(receiver.keepalives, <bool>[true]);
      expect(jsonEncode(receiver.bodies.single).length, lessThanOrEqualTo(600));
      final dropped = receiver.list('events').last;
      expect(dropped['name'], 'diagnostics_dropped');
    });
  });

  test('flush completes once the report is taken', () {
    run((async) {
      final t = telemetry(async);
      t.event('a');
      var done = false;
      t.flush().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);
      expect(receiver.bodies, hasLength(1));
    });
  });

  test('calls and work go as spans with a resource', () {
    run((async) {
      final t = telemetry(async);
      expect(t.spansOn(), isTrue);
      t.reportCall(
        const CallReport(
          traceId: '4bf92f3577b34da6a3ce929d0e0e4736',
          spanId: '00f067aa0ba902b7',
          name: 'GET /n',
          startTime: 5,
          endTime: 9,
          failed: true,
        ),
      );
      async.elapse(const Duration(seconds: 5));
      final traces = receiver.bodies.single['traces']! as Map<String, Object?>;
      final encoded = jsonEncode(traces);
      expect(encoded, contains('"service.name"'));
      expect(encoded, contains('"startTimeUnixNano":"5000000"'));
      expect(encoded, contains('"status":{"code":2}'));
      expect(encoded, contains('"name":"app-calls"'));
    });
  });

  test('stop cancels the timers and drops what waits', () {
    run((async) {
      final t = telemetry(async);
      t.event('a');
      t.stop();
      expect(async.pendingTimers, isEmpty);
      expect(receiver.bodies, isEmpty);
    });
  });
}
