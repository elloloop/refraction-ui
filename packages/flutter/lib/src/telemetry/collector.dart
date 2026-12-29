/// Batches reports and sends them to the collector, as
/// `@refraction-ui/logger` `collector.ts` does: repeats are counted, each name
/// is limited, queues are bounded, a request is retried once and an unreachable
/// receiver pauses sending.
library;

import 'dart:async';
import 'dart:convert';

import 'collector_transport.dart' as platform;
import 'collector_wire.dart';
import 'types.dart';

/// How long a report waits for others.
const Duration batchDelay = Duration(milliseconds: 5000);

/// Reports in one request.
const int maxBatch = 20;

/// Reports waiting at most.
const int maxQueue = 50;

/// Trace spans waiting at most.
const int maxSpanQueue = 100;

/// Trace spans in one request.
const int maxSpanBatch = 50;

/// Measurements waiting at most.
const int maxMeasurementQueue = 50;

/// Measurements in one request.
const int maxMeasurementBatch = 20;

/// Window in which equal reports are counted instead of sent.
const Duration repeatWindow = Duration(milliseconds: 60000);

/// Distinct reports remembered for counting.
const int maxKeys = 200;

/// Distinct lines of one name sent per window.
const int maxLinesPerName = 10;

/// First pause after a lost request.
const Duration firstPause = Duration(seconds: 30);

/// Longest pause.
const Duration longestPause = Duration(minutes: 5);

/// Event saying how much was dropped.
const String droppedEvent = 'diagnostics_dropped';

/// `kind` of the dropped count when it counts spans.
const String droppedSpansKind = 'spans';

/// Said once when the receiver cannot be reached.
const String receiverUnreachable =
    'Telemetry: the receiver could not be reached or did not take a report, '
    'so it was dropped.';

/// Frames a trimmed exception keeps in a closing request.
const int closingFrames = 5;

/// Wait before the one retry.
const Duration retryDelay = Duration(seconds: 2);

/// Longest wait a retry is made for.
const Duration longestRetryWait = Duration(seconds: 30);

class _Line {
  _Line(this.item, this.key, this.at, this.group);

  final Map<String, Object?> item;
  final String key;
  final int at;
  final String? group;
}

class _Counted {
  _Counted(this.until, this.group, {required this.over});

  final int until;
  final String? group;
  final bool over;
  _Line? last;
  int count = 0;
}

class _Queued {
  const _Queued(this.item, {this.reports = 0, this.spans = 0});

  final Map<String, Object?> item;
  final int reports;
  final int spans;
}

class _Batch {
  _Batch(this.items, this.spans, this.measurements);

  final List<_Queued> items;
  final List<Map<String, Object?>> spans;
  final List<Map<String, Object?>> measurements;
}

class _Retry {
  _Retry(this.batch);

  final _Batch batch;
  bool due = false;
}

int _sum(Iterable<int> values) => values.fold(0, (a, b) => a + b);

String _isoTime(int ms) =>
    DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toIso8601String();

Map<String, Object?> _stamped(Map<String, Object?> item, int at, int repeats) {
  final field = item.containsKey('context') ? 'context' : 'attributes';
  return <String, Object?>{
    ...item,
    'timestamp': _isoTime(at),
    field: <String, Object?>{
      ...?item[field] as Map<String, Object?>?,
      if (repeats > 0) 'repeated': '$repeats',
    },
  };
}

/// The queue in front of one collector URL.
class Collector {
  /// Creates a [Collector].
  Collector({
    required this.url,
    required this.domain,
    required this.meta,
    required this.now,
    required this.warn,
    this.resource,
    Deliver? deliver,
    SetTimer? setTimer,
    int? keepaliveBudget,
  }) : _deliver = deliver ?? platform.deliver,
       _setTimer = setTimer,
       _keepaliveBudget = keepaliveBudget ?? platform.keepaliveBudget;

  /// Where requests go.
  final String url;

  /// Domain of the events.
  final String domain;

  /// The `meta` of each request, read as it is sent.
  final Map<String, Object?> Function() meta;

  /// Clock, epoch milliseconds.
  final int Function() now;

  /// Where a failure is said.
  final void Function(String) warn;

  /// OTLP resource; without one no trace span is kept.
  final List<Map<String, Object>>? resource;

  final Deliver _deliver;
  final SetTimer? _setTimer;

  /// Null where a closing app may send any size.
  final int? _keepaliveBudget;

  final Map<String, _Counted> _counted = <String, _Counted>{};
  final Set<Timer> _timers = <Timer>{};
  final List<Completer<void>> _idle = <Completer<void>>[];
  _Retry? _retry;
  List<_Queued> _queue = <_Queued>[];
  List<Map<String, Object?>> _spans = <Map<String, Object?>>[];
  List<Map<String, Object?>> _measurements = <Map<String, Object?>>[];
  int _dropped = 0;
  int _droppedSpans = 0;
  bool _timerSet = false;
  bool _pauseTimerSet = false;
  int _pausedUntil = 0;
  Duration _nextPause = firstPause;
  bool _warned = false;
  int _keepaliveBytes = 0;
  int _inFlight = 0;
  bool _draining = false;
  bool _stopped = false;

  void _after(Duration delay, void Function() run) {
    final custom = _setTimer;
    if (custom != null) {
      custom(run, delay);
      return;
    }
    late final Timer timer;
    timer = Timer(delay, () {
      _timers.remove(timer);
      run();
    });
    _timers.add(timer);
  }

  void _contained(String what, void Function() work) {
    try {
      work();
    } catch (error) {
      warn("Telemetry: the collector's $what failed ($error).");
    }
  }

  /// Takes one exception, event or log item.
  void report(
    Map<String, Object?> item,
    String key, {
    required int at,
    String? group,
  }) {
    if (!_stopped) _place(_Line(item, key, at, group), 1);
  }

  /// Takes one trace span.
  void span(Map<String, Object?> span) {
    if (_stopped || resource == null) return;
    if (_spans.length >= maxSpanQueue) {
      _spans.removeAt(0);
      _droppedSpans += 1;
    }
    _spans.add(span);
    if (_spans.length >= maxSpanBatch) {
      _contained('span batch', () => _next(false));
    } else {
      _wait();
    }
  }

  /// Takes one measurement.
  void measurement(Map<String, Object?> item, {required int at}) {
    if (_stopped) return;
    if (_measurements.length >= maxMeasurementQueue) {
      _dropped += 1;
      return;
    }
    _measurements.add(<String, Object?>{...item, 'timestamp': _isoTime(at)});
    _wait();
  }

  /// Sends what waits. A [closing] app sends every batch at once; otherwise
  /// they go one after another, retried as usual, and the future completes when
  /// nothing is waiting or what waits is paused.
  Future<void> flush({bool closing = true}) {
    _contained('flush', closing ? _sendClosing : _sendAll);
    if (closing || _isIdle()) return Future<void>.value();
    final done = Completer<void>();
    _idle.add(done);
    return done.future;
  }

  /// Drops what waits and cancels the timers.
  void stop() {
    _stopped = true;
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
    _queue = <_Queued>[];
    _spans = <Map<String, Object?>>[];
    _measurements = <Map<String, Object?>>[];
    _counted.clear();
    _retry = null;
    _draining = false;
    _settleIdle();
  }

  bool _isIdle() =>
      _stopped ||
      now() < _pausedUntil ||
      (_inFlight == 0 && _retry == null && !_draining && !_waiting());

  void _settleIdle() {
    if (!_isIdle()) return;
    for (final done in _idle) {
      done.complete();
    }
    _idle.clear();
  }

  void _enqueue(_Line line, int count) {
    _queue.add(
      _Queued(_stamped(line.item, line.at, count - 1), reports: count),
    );
  }

  _Counted _startCounting(String key, String? group, {required bool over}) {
    if (_counted.length >= maxKeys) {
      final oldest = _counted.keys.first;
      final entry = _counted.remove(oldest)!;
      final last = entry.last;
      if (last != null) _enqueue(last, entry.count);
    }
    return _counted[key] = _Counted(
      now() + repeatWindow.inMilliseconds,
      group,
      over: over,
    );
  }

  void _countIn(_Counted entry, _Line line, int count) {
    entry.last = line;
    entry.count += count;
    _wait();
  }

  bool _atLimit(String? group) {
    if (group == null) return false;
    var sent = 0;
    for (final entry in _counted.values) {
      if (!entry.over && entry.group == group && now() < entry.until) sent += 1;
    }
    return sent >= maxLinesPerName;
  }

  void _place(_Line line, int count, {bool always = false}) {
    final same = _counted[line.key];
    if (same != null && (same.last != null || now() < same.until)) {
      _countIn(same, line, count);
      return;
    }
    if (!always && _atLimit(line.group)) {
      final key = 'over|${line.group}';
      _countIn(
        _counted[key] ?? _startCounting(key, line.group, over: true),
        line,
        count,
      );
      return;
    }
    if (_queue.length >= maxQueue) {
      _dropped += count;
      return;
    }
    // Taken out and put back at the end: the table's order is its age.
    _counted.remove(line.key);
    _startCounting(line.key, line.group, over: false);
    _enqueue(line, count);
    _wait();
  }

  (String, _Line, int)? _nextCounted(bool everything) {
    (String, _Line, int)? repeat;
    for (final MapEntry(:key, value: entry) in _counted.entries) {
      final last = entry.last;
      if (last == null) continue;
      if (entry.over && (everything || !_atLimit(entry.group))) {
        return (key, last, entry.count);
      }
      if (!entry.over && (everything || now() >= entry.until)) {
        repeat ??= (key, last, entry.count);
      }
    }
    return repeat;
  }

  void _releaseCounted(bool everything) {
    while (_queue.length < maxBatch) {
      final next = _nextCounted(everything);
      if (next == null) return;
      final (key, last, count) = next;
      _counted.remove(key);
      _place(last, count, always: everything);
    }
  }

  bool _isCounting() => _counted.values.any((entry) => entry.last != null);

  void _lost(Duration atLeast) {
    final pause = _nextPause > atLeast ? _nextPause : atLeast;
    _pausedUntil = now() + pause.inMilliseconds;
    final doubled = _nextPause * 2;
    _nextPause = doubled > longestPause ? longestPause : doubled;
    if (_warned) return;
    _warned = true;
    warn(receiverUnreachable);
  }

  _Queued _droppedItem(int count, {bool ofSpans = false}) => _Queued(
    _stamped(
      <String, Object?>{
        'name': droppedEvent,
        'domain': domain,
        'attributes': <String, Object?>{
          'count': '$count',
          if (ofSpans) 'kind': droppedSpansKind,
        },
      },
      now(),
      0,
    ),
    reports: ofSpans ? 0 : count,
    spans: ofSpans ? count : 0,
  );

  void _lose(_Batch batch) {
    _dropped +=
        _sum(batch.items.map((q) => q.reports)) + batch.measurements.length;
    _droppedSpans += _sum(batch.items.map((q) => q.spans)) + batch.spans.length;
  }

  String _bodyOf(_Batch batch) => jsonEncode(
    collectorBody(
      meta(),
      <Map<String, Object?>>[for (final q in batch.items) q.item],
      resource: resource,
      spans: batch.spans,
      measurements: batch.measurements,
    ),
  );

  static int _bytesOf(String text) => utf8.encode(text).length;

  static _Queued _trimmed(_Queued queued) {
    final stacktrace = queued.item['stacktrace'] as Map<String, Object?>?;
    final frames = stacktrace?['frames'] as List<Object?>?;
    if (frames == null || frames.length <= closingFrames) return queued;
    return _Queued(
      <String, Object?>{
        ...queued.item,
        'stacktrace': <String, Object?>{
          'frames': frames.sublist(0, closingFrames),
        },
      },
      reports: queued.reports,
      spans: queued.spans,
    );
  }

  /// [batch] cut to the room left for keepalive requests, or null.
  _Batch? _fitClosing(_Batch batch, int budget) {
    final room = budget - _keepaliveBytes;
    final items = batch.items.map(_trimmed).toList();
    var measurements = batch.measurements;
    var lostHere = 0;
    var lostSpansHere = 0;
    _Batch compose(List<Map<String, Object?>> spans) => _Batch(
      <_Queued>[
        ...items,
        if (lostHere > 0) _droppedItem(lostHere),
        if (lostSpansHere > 0) _droppedItem(lostSpansHere, ofSpans: true),
      ],
      spans,
      measurements,
    );
    bool fits(List<Map<String, Object?>> spans) =>
        _bytesOf(_bodyOf(compose(spans))) <= room;
    const none = <Map<String, Object?>>[];
    while ((items.isNotEmpty || measurements.isNotEmpty) && !fits(none)) {
      if (measurements.isNotEmpty) {
        measurements = measurements.sublist(0, measurements.length - 1);
        lostHere += 1;
        continue;
      }
      final last = items.removeLast();
      lostHere += last.reports;
      lostSpansHere += last.spans;
    }
    if (!fits(none)) {
      _lose(batch);
      return null;
    }
    // The most spans that still fit, found by halving.
    var low = 0;
    var high = batch.spans.length;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (fits(batch.spans.sublist(0, mid))) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    _droppedSpans += batch.spans.length - low;
    return compose(batch.spans.sublist(0, low));
  }

  void _send(_Batch batch, {required bool closing, required int attempt}) {
    var sent = batch;
    var body = _bodyOf(sent);
    var size = _bytesOf(body);
    final budget = _keepaliveBudget;
    var keepalive = budget == null ? closing : _keepaliveBytes + size <= budget;
    if (budget != null && !keepalive && closing) {
      // A closing page cannot send an ordinary request, so it shrinks.
      final fitted = _fitClosing(batch, budget);
      if (fitted == null) return;
      sent = fitted;
      body = _bodyOf(sent);
      size = _bytesOf(body);
      keepalive = true;
    }
    if (keepalive) _keepaliveBytes += size;
    _inFlight += 1;
    // A deliver that throws or rejects is a request that did not arrive.
    unawaited(
      Future<Delivery>.sync(() => _deliver(url, body, keepalive: keepalive))
          .catchError(
            (Object _) => const Delivery(taken: false, retryable: true),
          )
          .then((delivery) {
            if (keepalive) _keepaliveBytes -= size;
            _inFlight -= 1;
            _contained(
              'delivery',
              () => _settle(sent, delivery, closing: closing, attempt: attempt),
            );
            _settleIdle();
          }),
    );
  }

  void _settle(
    _Batch batch,
    Delivery delivery, {
    required bool closing,
    required int attempt,
  }) {
    if (delivery.taken) {
      _nextPause = firstPause;
      _next(false);
      return;
    }
    final wait = delivery.retryAfter ?? retryDelay;
    if (delivery.retryable &&
        attempt == 0 &&
        !closing &&
        !_stopped &&
        wait <= longestRetryWait) {
      final held = _retry = _Retry(batch);
      _after(wait, () {
        _contained('retry', () {
          // A closing app may already have sent it.
          if (_retry != held) return;
          held.due = true;
          _next(false);
        });
      });
      return;
    }
    _lose(batch);
    _draining = false;
    _lost(delivery.retryAfter ?? Duration.zero);
    _next(false);
  }

  void _wait() {
    if (_timerSet) return;
    _timerSet = true;
    _after(batchDelay, () {
      _timerSet = false;
      _contained('batch timer', () => _next(true));
    });
  }

  bool _waiting() =>
      _queue.isNotEmpty || _spans.isNotEmpty || _measurements.isNotEmpty;

  void _queueLosses() {
    if (_dropped > 0) {
      final count = _dropped;
      _dropped = 0;
      _queue.add(_droppedItem(count));
    }
    if (_droppedSpans > 0) {
      final count = _droppedSpans;
      _droppedSpans = 0;
      _queue.add(_droppedItem(count, ofSpans: true));
    }
  }

  void _next(bool due) {
    if (_stopped || _inFlight > 0) return;
    final paused = _pausedUntil - now();
    if (paused > 0) {
      if (_pauseTimerSet || !(_retry != null || _waiting() || _isCounting())) {
        return;
      }
      _pauseTimerSet = true;
      _after(Duration(milliseconds: paused), () {
        _pauseTimerSet = false;
        _contained('pause timer', () => _next(true));
      });
      return;
    }
    final retry = _retry;
    if (retry != null) {
      if (!retry.due) return;
      _retry = null;
      _send(retry.batch, closing: false, attempt: 1);
      return;
    }
    if (due || _draining || _fullBatchWaits()) {
      _sendBatch(_draining);
    } else if (_waiting() || _isCounting()) {
      _wait();
    }
  }

  bool _fullBatchWaits() =>
      _queue.length >= maxBatch ||
      _spans.length >= maxSpanBatch ||
      _measurements.length >= maxMeasurementBatch;

  static List<T> _take<T>(List<T> from, int count) {
    final end = from.length < count ? from.length : count;
    final taken = from.sublist(0, end);
    from.removeRange(0, end);
    return taken;
  }

  void _sendBatch(bool all) {
    _queueLosses();
    _releaseCounted(all);
    if (_waiting()) {
      _send(
        _Batch(
          _take(_queue, maxBatch),
          _take(_spans, maxSpanBatch),
          _take(_measurements, maxMeasurementBatch),
        ),
        closing: false,
        attempt: 0,
      );
    } else {
      _draining = false;
    }
    if (_waiting() || _isCounting()) _wait();
  }

  void _sendClosing() {
    if (_stopped) return;
    if (now() < _pausedUntil) {
      _next(false);
      return;
    }
    _draining = false;
    // A batch waiting for its retry would be lost with the app: it goes now.
    final retry = _retry;
    if (retry != null) {
      _retry = null;
      _send(retry.batch, closing: true, attempt: 1);
    }
    _queueLosses();
    do {
      _releaseCounted(true);
      if (!_waiting()) break;
      // Requests share one keepalive budget: while reports wait behind this
      // batch, spans and measurements stay back.
      final reportsBehind = _queue.length > maxBatch || _isCounting();
      _send(
        _Batch(
          _take(_queue, maxBatch),
          reportsBehind
              ? <Map<String, Object?>>[]
              : _take(_spans, maxSpanBatch),
          reportsBehind
              ? <Map<String, Object?>>[]
              : _take(_measurements, maxMeasurementBatch),
        ),
        closing: true,
        attempt: 0,
      );
    } while (_waiting() || _isCounting());
  }

  void _sendAll() {
    _draining = true;
    _next(true);
  }
}
