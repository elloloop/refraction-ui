/// PII redaction.
///
/// A built-in deny-list of well-known PII key names (email/phone/name and
/// common variants) plus any caller-supplied `redactKeys`. Matching is
/// case-insensitive and substring-based so `userEmail`, `email_address`,
/// `phoneNumber`, `fullName`, etc. are all caught. Redaction recurses into
/// nested maps and lists so PII cannot hide one level down.
library;

import 'dart:convert';

import 'types.dart';

/// Built-in PII deny-list (substring, case-insensitive, separator-insensitive).
const List<String> piiDenyList = [
  'email',
  'phone',
  'mobile',
  'firstname',
  'lastname',
  'fullname',
  'givenname',
  'surname',
  'password',
  'passwd',
  'ssn',
  'creditcard',
  'cardnumber',
  'cvv',
  'dob',
  'dateofbirth',
  'address',
];

/// Keys that are PII only as an *exact* (normalised) match.
const List<String> piiExactKeys = ['name'];

/// Replacement token written in place of a redacted value.
const String redacted = '[REDACTED]';

String _normalize(String key) =>
    key.toLowerCase().replaceAll(RegExp(r'[_\-\s]'), '');

/// Build a key matcher from the deny-list + extra keys. `extra` entries match
/// exactly (case-insensitive, normalised); deny-list entries match as
/// substrings.
class Redactor {
  Redactor([List<String> extraKeys = const []])
    : _exact = {...extraKeys.map(_normalize), ...piiExactKeys.map(_normalize)},
      _deny = piiDenyList.map(_normalize).toList();

  final Set<String> _exact;
  final List<String> _deny;

  bool shouldRedact(String key) {
    final n = _normalize(key);
    if (_exact.contains(n)) return true;
    return _deny.any(n.contains);
  }

  /// Redact a properties/traits bag (returns a new map that is safe to send as
  /// JSON, see [jsonSafe]).
  AnalyticsProperties? redact(AnalyticsProperties? props) {
    if (props == null) return null;
    return _walk(props, shouldRedact, <Object>{}) as AnalyticsProperties;
  }
}

/// [values] with everything JSON cannot carry turned into what it can, so one
/// value never loses the batch it is in: a date becomes ISO-8601 text, an enum
/// its name, an object its `toJson()`; a number that is not finite, a cycle and
/// an object with no JSON form become null.
Map<String, Object?> jsonSafe(Map<String, Object?> values) =>
    _walk(values, (_) => false, <Object>{}) as Map<String, Object?>;

/// [open] holds the collections being walked, to stop at a cycle.
Object? _walk(Object? value, bool Function(String) hidden, Set<Object> open) {
  if (value == null || value is bool || value is String) return value;
  if (value is num) return value.isFinite ? value : null;
  if (value is DateTime) return value.toUtc().toIso8601String();
  if (value is Enum) return value.name;
  if (value is Uri || value is BigInt) return '$value';
  if (value is! Map && value is! Iterable) {
    final Object? encoded;
    try {
      encoded = jsonDecode(jsonEncode(value));
    } on JsonUnsupportedObjectError {
      return null;
    }
    return _walk(encoded, hidden, open);
  }
  if (!open.add(value)) return null;
  final Object out = value is Map
      ? <String, Object?>{
          for (final MapEntry(:key, value: v) in value.entries)
            '$key': hidden('$key') ? redacted : _walk(v, hidden, open),
        }
      : <Object?>[for (final v in value as Iterable) _walk(v, hidden, open)];
  open.remove(value);
  return out;
}
