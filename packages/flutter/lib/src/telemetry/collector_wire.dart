/// The request body of the collector, as `@refraction-ui/logger`
/// `collector-wire.ts` writes it.
library;

/// SDK named when the app names none.
const Map<String, String> collectorSdk = <String, String>{
  'name': 'refraction-ui-telemetry',
  'version': '1',
};

/// OTLP span kind of an outgoing call.
const int otlpClientKind = 3;

/// OTLP span kind of the app's own work.
const int otlpInternalKind = 1;

const String _callSpanScope = 'app-calls';

/// One OTLP string attribute.
Map<String, Object> otlpAttribute(String key, String value) => <String, Object>{
  'key': key,
  'value': <String, String>{'stringValue': value},
};

/// Epoch milliseconds as the nanosecond string OTLP wants.
String unixNanos(int ms) => ms == 0 ? '0' : '${ms}000000';

/// Puts items (exceptions have a `type`, events a `name`, logs a `level`),
/// spans and measurements under their keys.
Map<String, Object?> collectorBody(
  Map<String, Object?> meta,
  List<Map<String, Object?>> items, {
  List<Map<String, Object>>? resource,
  List<Map<String, Object?>> spans = const <Map<String, Object?>>[],
  List<Map<String, Object?>> measurements = const <Map<String, Object?>>[],
}) {
  List<Map<String, Object?>> having(String key) =>
      items.where((item) => item.containsKey(key)).toList();
  final exceptions = having('type');
  final events = having('name');
  final logs = having('level');
  return <String, Object?>{
    'meta': meta,
    if (exceptions.isNotEmpty) 'exceptions': exceptions,
    if (events.isNotEmpty) 'events': events,
    if (logs.isNotEmpty) 'logs': logs,
    if (resource != null && spans.isNotEmpty)
      'traces': <String, Object?>{
        'resourceSpans': <Object>[
          <String, Object?>{
            'resource': <String, Object>{'attributes': resource},
            'scopeSpans': <Object>[
              <String, Object?>{
                'scope': <String, String>{'name': _callSpanScope},
                'spans': spans,
              },
            ],
          },
        ],
      },
    if (measurements.isNotEmpty) 'measurements': measurements,
  };
}
