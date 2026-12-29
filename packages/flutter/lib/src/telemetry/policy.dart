/// What an app allows in its reports, and how every value is made safe before
/// it reaches a sink.
library;

import 'dart:convert';

import 'scrub.dart';
import 'stack_frames.dart';

/// Longest value a record carries unless the policy says otherwise.
const int maxValueLength = 300;

/// Longest text read by the scrubber; what follows is dropped.
const int _maxScrubbedLength = 16384;

/// How far back the word split by that limit is looked for.
const int _splitWordLength = 256;

/// The message of a log line whose name the policy refuses.
const String refusedName = 'log_name_refused';

/// The field listing the keys a policy refused.
const String refusedKeysField = 'refused_keys';

/// The field of an exception naming where it was caught.
const String exceptionSourceField = 'source';

/// What [TelemetryPolicy.describeError] says of an error.
class ErrorDescription {
  /// Creates an [ErrorDescription].
  const ErrorDescription({this.type, this.value, this.context});

  /// Replaces the error's type.
  final String? type;

  /// Replaces the error's message.
  final String? value;

  /// Fields added to the record.
  final Map<String, String>? context;
}

/// The app's rules for what its reports may carry.
class TelemetryPolicy {
  /// Creates a [TelemetryPolicy].
  const TelemetryPolicy({
    this.checkName,
    this.refusedAs,
    this.ignore,
    this.ignoreMessages = const <Pattern>[],
    this.describeError,
    this.scrub,
    this.maxValueLength,
  });

  /// Whether a log line or a piece of work may carry this name.
  final bool Function(String name)? checkName;

  /// The name to list a key under when it may not be sent, else null.
  final String? Function(String key)? refusedAs;

  /// Errors never reported.
  final bool Function(Object? error)? ignore;

  /// Errors whose message matches one of these are never reported.
  final List<Pattern> ignoreMessages;

  /// Overrides how an error is described.
  final ErrorDescription? Function(Object? error)? describeError;

  /// Replaces the built-in scrubber.
  final String Function(String text)? scrub;

  /// Longest value a record carries (default 300).
  final int? maxValueLength;
}

/// An error whose type and message are already known as text, such as one
/// saved by an earlier run or sent from another isolate.
class ReportedError implements Exception {
  /// Creates a [ReportedError].
  const ReportedError(this.type, this.message, [this.stack]);

  /// Its type name.
  final String type;

  /// Its message.
  final String message;

  /// Its stack trace, as text.
  final String? stack;

  @override
  String toString() => message;
}

/// [value] as the text a record carries: numbers and lists as the web library
/// writes them, and a map only by its kind, so nothing nested leaves unchecked.
String? textOf(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  try {
    if (value is double &&
        value.isFinite &&
        value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }
    if (value is Map) return '[object Object]';
    if (value is Iterable) {
      return value.map((item) => textOf(item) ?? '').join(',');
    }
    if (value is DateTime) return value.toUtc().toIso8601String();
    return value.toString();
  } catch (_) {
    // A value that cannot describe itself is left out.
    return null;
  }
}

/// The type name an error is reported under.
String exceptionTypeOf(Object? error) {
  if (error is ReportedError) return error.type;
  if (error is Error || error is Exception) {
    final name = error.runtimeType.toString().replaceFirst(RegExp('^_'), '');
    return name.isEmpty ? 'Error' : name;
  }
  return error is String ? 'string' : 'unknown';
}

/// The message of an error, without the type name its text starts with.
String messageOf(Object? error) {
  if (error is String) return error;
  if (error is! Error && error is! Exception) return '';
  final text = textOf(error) ?? '';
  final prefix = '${exceptionTypeOf(error)}: ';
  return text.startsWith(prefix) ? text.substring(prefix.length) : text;
}

/// A [TelemetryPolicy] with its defaults filled in.
class ResolvedPolicy {
  /// Creates the resolved form of [policy].
  ResolvedPolicy([this.policy = const TelemetryPolicy()]);

  /// The rules as given.
  final TelemetryPolicy policy;

  int get _max => policy.maxValueLength ?? maxValueLength;

  /// Whether [name] may be a log or work name.
  bool checkName(String name) => policy.checkName?.call(name) ?? true;

  /// Whether [error] is never reported.
  bool isIgnored(Object? error) {
    if (policy.ignore?.call(error) ?? false) return true;
    final message = messageOf(error);
    return policy.ignoreMessages.any(
      (pattern) => pattern.allMatches(message).isNotEmpty,
    );
  }

  /// [value] scrubbed, not cut to the value length.
  String scrub(String value) {
    final scrubAll = policy.scrub ?? scrubText;
    final limit = _max > _maxScrubbedLength ? _max : _maxScrubbedLength;
    if (value.length <= limit) return scrubAll(value);
    final scrubbed = scrubAll(value.substring(0, limit));
    final floor = scrubbed.length > _splitWordLength
        ? scrubbed.length - _splitWordLength
        : 0;
    var cut = scrubbed.length;
    while (cut > floor && scrubbed[cut - 1].trim().isNotEmpty) {
      cut -= 1;
    }
    return '${scrubbed.substring(0, cut)}$scrubbedMarker';
  }

  /// [text] scrubbed and cut to the value length.
  String clean(String text) {
    final scrubbed = scrub(text);
    return scrubbed.length > _max ? scrubbed.substring(0, _max) : scrubbed;
  }

  /// The attributes of a caller: refused keys listed, the rest scrubbed and
  /// cut. [allow] names a key let through whatever [TelemetryPolicy.refusedAs]
  /// says.
  Map<String, String> allowedAttributes(
    Map<String, Object?> attributes, {
    String? allow,
  }) {
    final kept = <String, String>{};
    final refused = <String>{};
    attributes.forEach((key, value) {
      // Only the policy lists refused keys, so the list cannot be forged.
      if (key == refusedKeysField || scrub(key) == refusedKeysField) return;
      final listedAs = key == allow ? null : policy.refusedAs?.call(key);
      if (listedAs != null) {
        refused.add(listedAs);
        return;
      }
      final text = textOf(value);
      if (text != null) kept[scrub(key)] = clean(text);
    });
    if (refused.isNotEmpty) {
      kept[refusedKeysField] = clean((refused.toList()..sort()).join(','));
    }
    return kept;
  }

  /// The logger's own fields: scrubbed and cut, never refused.
  Map<String, String> cleanedContext(Map<String, Object?> context) {
    final kept = <String, String>{};
    context.forEach((key, value) {
      final text = textOf(value);
      if (text != null) kept[scrub(key)] = clean(text);
    });
    return kept;
  }
}

/// An error as a record describes it.
class ExceptionParts {
  /// Reads [error] under [policy].
  factory ExceptionParts.of(
    Object? error,
    StackTrace? stackTrace,
    ResolvedPolicy policy,
  ) {
    final description = policy.policy.describeError?.call(error);
    final stack = error is ReportedError
        ? error.stack
        : (stackTrace ?? (error is Error ? error.stackTrace : null))
              ?.toString();
    return ExceptionParts._(
      policy.clean(description?.type ?? exceptionTypeOf(error)),
      policy.clean(description?.value ?? messageOf(error)),
      <StackFrame>[
        for (final frame in stackFrames(stack))
          StackFrame(
            filename: policy.clean(frame.filename),
            function: policy.clean(frame.function),
            lineno: frame.lineno,
            colno: frame.colno,
          ),
      ],
      policy.cleanedContext(description?.context ?? const <String, String>{}),
    );
  }

  ExceptionParts._(this.type, this.value, this.frames, this.described);

  /// Type name.
  final String type;

  /// Message.
  final String value;

  /// Stack frames.
  final List<StackFrame> frames;

  /// Fields the policy added.
  final Map<String, String> described;

  /// What makes two reports the same one.
  String key(String? source) {
    final top = frames.isEmpty ? null : frames.first;
    return <String>[
      type,
      value,
      source ?? '',
      top?.filename ?? '',
      top == null ? '' : '${top.lineno}',
    ].join('|');
  }
}

/// Fields that differ between otherwise equal lines.
const Set<String> _traceIdKeys = <String>{'trace_id', 'work_trace_id'};

/// What makes two log lines the same one.
String logKey(String level, String name, Map<String, String> details) {
  final keys = details.keys.where((k) => !_traceIdKeys.contains(k)).toList()
    ..sort();
  return 'log|$level|$name|'
      '${jsonEncode(<Object>[
        for (final k in keys) <String>[k, details[k]!],
      ])}';
}
