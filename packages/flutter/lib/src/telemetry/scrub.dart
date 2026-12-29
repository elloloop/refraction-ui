/// Removes secrets and personal data from text before it leaves the app in a
/// telemetry report.
///
/// [scrubUrl] drops a URL's user info, redacts the values of query and fragment
/// parameters whose names carry secrets (`token`, `code`, `state`,
/// `signature`, …), including inside a URL carried in another parameter, and
/// redacts any parameter value or path segment that holds an email address or a
/// phone number. [scrubPath] also redacts a path's identifiers. [scrubText]
/// finds URLs, bearer and basic credentials, JWTs, `name=value` secrets, email
/// addresses and international phone numbers inside free text.
///
/// The rules are those of `@refraction-ui/shared` `scrub.ts`: change them in
/// both.
library;

import 'dart:convert';

/// What a scrubbed value is replaced with.
const String scrubbedMarker = 'redacted';

const Set<String> _secretParameters = <String>{
  'code', 'state', 'key', 'sig', 'signature', 'password', 'passwd', 'pwd',
  'token', 'access_token', 'refresh_token', 'id_token', 'client_secret',
  'secret', 'apikey', 'api_key', 'otp', 'ticket', 'session', 'sessionid',
  'session_id', 'auth', 'authorization', 'jwt', 'assertion', 'samlresponse',
  'code_verifier', 'credential', 'access_key', 'auth_code', 'private_key',
  'sid', 'sessid', 'jsessionid', 'phpsessid', 'cookie', 'set-cookie', 'pw',
  'pass', 'pin', //
};

/// A parameter whose name contains one of these is secret too.
const List<String> _secretFragments = <String>[
  'token', 'secret', 'password', 'signature', 'credential', 'apikey',
  'api_key', 'api-key', 'access_key', 'private_key', 'session', 'sessid',
  '.sid', 'passphrase', //
];

/// Secret names that are also everyday words (`error code: 500`): secret after
/// `=`, but not after `:`.
const Set<String> _everydayNames = <String>{
  'code',
  'state',
  'key',
  'sig',
  'ticket',
  'auth',
  'otp',
  'pw',
  'pass',
  'pin',
};

/// How deep URLs carried in parameters are followed.
const int _maxNesting = 4;

/// Stands for the origin of a relative URL carried in a parameter.
const String _nestedOrigin = 'http://nested.invalid';

/// Whether a query or fragment parameter named [name] carries a secret.
bool isSecretParameter(String name) {
  final lower = name.toLowerCase();
  return _secretParameters.contains(lower) ||
      _secretFragments.any(lower.contains);
}

// ---- percent encoding ------------------------------------------------------

int _hex(int c) {
  if (c >= 0x30 && c <= 0x39) return c - 0x30;
  final lower = c | 0x20;
  if (lower >= 0x61 && lower <= 0x66) return lower - 0x61 + 10;
  return -1;
}

/// The bytes of [text] with each `%XX` read as one byte; null when [strict] and
/// a `%` is not followed by two hex digits.
List<int>? _percentBytes(String text, {required bool strict}) {
  final units = utf8.encode(text);
  final bytes = <int>[];
  for (var i = 0; i < units.length; i++) {
    if (units[i] != 0x25) {
      bytes.add(units[i]);
      continue;
    }
    final high = i + 2 < units.length ? _hex(units[i + 1]) : -1;
    final low = high < 0 ? -1 : _hex(units[i + 2]);
    if (low < 0) {
      if (strict) return null;
      bytes.add(units[i]);
      continue;
    }
    bytes.add(high * 16 + low);
    i += 2;
  }
  return bytes;
}

/// [text] percent-decoded, or as it is when it is not valid percent-encoding.
String _decoded(String text) {
  if (!text.contains('%')) return text;
  final bytes = _percentBytes(text, strict: true);
  if (bytes == null) return text;
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return text;
  }
}

String _formDecoded(String text) => utf8.decode(
  _percentBytes(text.replaceAll('+', ' '), strict: false)!,
  allowMalformed: true,
);

final RegExp _formSafe = RegExp(r'[A-Za-z0-9*\-._]');

String _formEncoded(String text) {
  final out = StringBuffer();
  for (final byte in utf8.encode(text)) {
    final c = String.fromCharCode(byte);
    if (byte == 0x20) {
      out.write('+');
    } else if (byte < 0x80 && _formSafe.hasMatch(c)) {
      out.write(c);
    } else {
      out.write('%${byte.toRadixString(16).toUpperCase().padLeft(2, '0')}');
    }
  }
  return out.toString();
}

// ---- URLs ------------------------------------------------------------------

/// The parts of a URL, kept as written except where a URL parser normalizes
/// them (scheme and host case, default port, dot segments, an empty path).
class _Url {
  _Url({
    required this.scheme,
    required this.hasAuthority,
    required this.userInfo,
    required this.host,
    required this.path,
    required this.query,
    required this.fragment,
  });

  final String scheme;
  final bool hasAuthority;
  String userInfo;
  final String host;
  String path;
  String? query;
  String? fragment;

  String get origin => '$scheme://$host';

  String get relative =>
      '$path${(query ?? '').isEmpty ? '' : '?$query'}'
      '${(fragment ?? '').isEmpty ? '' : '#$fragment'}';

  @override
  String toString() {
    final out = StringBuffer('$scheme:');
    if (hasAuthority) {
      out.write('//');
      if (userInfo.isNotEmpty) out.write('$userInfo@');
      out.write(host);
    }
    out.write(path);
    if (query != null) out.write('?$query');
    if (fragment != null) out.write('#$fragment');
    return out.toString();
  }
}

const Map<String, String> _defaultPorts = <String, String>{
  'http': '80',
  'https': '443',
  'ws': '80',
  'wss': '443',
  'ftp': '21',
};

final RegExp _scheme = RegExp(r'^([A-Za-z][A-Za-z0-9+.\-]*):');
final RegExp _badHost = RegExp(r'[\s<>\\^|%]');

String _withoutDotSegments(String path) {
  final out = <String>[];
  final segments = path.split('/');
  for (var i = 0; i < segments.length; i++) {
    final segment = segments[i].toLowerCase().replaceAll('%2e', '.');
    final last = i == segments.length - 1;
    if (segment == '..') {
      if (out.length > 1) out.removeLast();
      if (last) out.add('');
    } else if (segment == '.') {
      if (last) out.add('');
    } else {
      out.add(segments[i]);
    }
  }
  return out.join('/');
}

/// [raw] read as a URL, against [base] when it is relative; null when it is not
/// one.
_Url? _parse(String raw, [String? base]) {
  var text = raw.trim();
  final match = _scheme.firstMatch(text);
  if (match == null) {
    if (base == null) return null;
    final from = _parse(base);
    if (from == null) return null;
    if (text.startsWith('//')) return _parse('${from.scheme}:$text');
    final String path;
    if (text.startsWith('/')) {
      path = text;
    } else if (text.isEmpty || text.startsWith('?') || text.startsWith('#')) {
      path = '${from.path}$text';
    } else {
      path = '${from.path.substring(0, from.path.lastIndexOf('/') + 1)}$text';
    }
    return _parse('${from.origin}$path');
  }
  final scheme = match.group(1)!.toLowerCase();
  var rest = text.substring(match.end);
  String? fragment;
  String? query;
  final hash = rest.indexOf('#');
  if (hash >= 0) {
    fragment = rest.substring(hash + 1);
    rest = rest.substring(0, hash);
  }
  final mark = rest.indexOf('?');
  if (mark >= 0) {
    query = rest.substring(mark + 1);
    rest = rest.substring(0, mark);
  }
  final special = _defaultPorts.containsKey(scheme);
  var userInfo = '';
  var host = '';
  var hasAuthority = false;
  if (special || rest.startsWith('//')) {
    hasAuthority = true;
    rest = rest.replaceFirst(RegExp(special ? r'^[/\\]*' : r'^//'), '');
    final slash = rest.indexOf('/');
    var authority = slash < 0 ? rest : rest.substring(0, slash);
    rest = slash < 0 ? '' : rest.substring(slash);
    final at = authority.lastIndexOf('@');
    if (at >= 0) {
      userInfo = authority.substring(0, at);
      authority = authority.substring(at + 1);
    }
    final port = RegExp(r':([^:\]]*)$').firstMatch(authority);
    if (port != null) {
      final number = port.group(1)!;
      final value = int.tryParse(number);
      if (number.isNotEmpty && (value == null || value < 0 || value > 65535)) {
        return null;
      }
      authority = authority.substring(0, port.start);
      if (number.isNotEmpty && '$value' != _defaultPorts[scheme]) {
        authority = '$authority:$value';
      }
    }
    host = special ? authority.toLowerCase() : authority;
    if (special && (host.isEmpty || _badHost.hasMatch(host))) return null;
    rest = _withoutDotSegments(rest);
    if (special && rest.isEmpty) rest = '/';
  }
  return _Url(
    scheme: scheme,
    hasAuthority: hasAuthority,
    userInfo: userInfo,
    host: host,
    path: rest,
    query: query,
    fragment: fragment,
  );
}

bool _carriesParameters(String value) {
  final start = value.indexOf(RegExp(r'[?#]'));
  return start != -1 && value.contains('=', start);
}

/// A URL carried in a parameter (`return_to=/page?token=…`), scrubbed.
String _scrubNested(String value, int depth) {
  final absolute = _parse(value);
  if (absolute != null) {
    final plain = !_carriesParameters(value) && absolute.userInfo.isEmpty;
    if (plain && _redactPersonal(_decoded(value)) == _decoded(value)) {
      return value;
    }
    return depth > _maxNesting
        ? scrubbedMarker
        : _scrubUrlAt(value, null, depth);
  }
  if (!_carriesParameters(value)) {
    if (_redactPersonal(value) != value) return scrubbedMarker;
    return _scrubEncodedAgain(value, depth);
  }
  if (depth > _maxNesting) return scrubbedMarker;
  final scrubbed = _scrubUrlAt(value, _nestedOrigin, depth);
  final resolved = _parse(scrubbed);
  if (resolved == null || resolved.origin != _nestedOrigin) return scrubbed;
  return resolved.relative;
}

/// A value encoded once more than its parameter needs: decoded and scrubbed,
/// and kept as written when that finds nothing to remove.
String _scrubEncodedAgain(String value, int depth) {
  final decoded = _decoded(value);
  if (decoded == value) return value;
  if (depth > _maxNesting) return scrubbedMarker;
  final scrubbed = _scrubNested(decoded, depth + 1);
  return scrubbed == decoded ? value : scrubbed;
}

/// The scrubbed form of a query string, or null when nothing in it changed.
String? _scrubParameters(String text, int depth) {
  var changed = false;
  final kept = <String>[];
  for (final pair in text.split('&')) {
    if (pair.isEmpty) continue;
    final equals = pair.indexOf('=');
    final name = _formDecoded(equals < 0 ? pair : pair.substring(0, equals));
    final value = equals < 0 ? '' : _formDecoded(pair.substring(equals + 1));
    final scrubbed = isSecretParameter(name)
        ? scrubbedMarker
        : _scrubNested(value, depth + 1);
    if (scrubbed != value) changed = true;
    kept.add('${_formEncoded(name)}=${_formEncoded(scrubbed)}');
  }
  return changed ? kept.join('&') : null;
}

/// [raw] without user info and with every secret parameter's value redacted, in
/// the query and in a fragment that carries parameters. A relative [raw] is
/// resolved against [base]. A URL that cannot be read is kept only up to its
/// query or fragment, without user info.
String scrubUrl(String raw, [String? base]) => _scrubUrlAt(raw, base, 0);

String _scrubUrlAt(String raw, String? base, int depth) {
  final url = _parse(raw, base);
  if (url == null) {
    return raw
        .split(RegExp(r'[?#]'))
        .first
        .replaceFirst(RegExp(r'//[^/]*@'), '//');
  }
  url.userInfo = '';
  if (url.hasAuthority) {
    url.path = _scrubPathSegments(url.path, (_) => false);
  }
  final query = url.query;
  if (query != null && query.isNotEmpty) {
    url.query = _scrubParameters(query, depth) ?? query;
  }
  final fragment = url.fragment;
  if (fragment != null && fragment.contains('=')) {
    // A hash router's route keeps its path; only what follows its `?` is
    // parameters. A fragment with no `?` is parameters throughout.
    final mark = fragment.indexOf('?');
    final route = mark == -1 ? '' : fragment.substring(0, mark + 1);
    final text = _scrubParameters(
      mark == -1 ? fragment : fragment.substring(mark + 1),
      depth,
    );
    if (text != null) url.fragment = '$route$text';
  }
  return url.toString();
}

String _scrubPathSegments(String path, bool Function(String) isIdentifier) =>
    path
        .split('/')
        .map((segment) {
          if (segment.isEmpty) return segment;
          final plain = _decoded(segment);
          return _redactPersonal(plain) != plain || isIdentifier(plain)
              ? scrubbedMarker
              : segment;
        })
        .join('/');

/// Whether a path segment names one record rather than a place in the app.
bool _isIdentifierSegment(String segment) {
  if (segment.length >= 32) return true;
  if (RegExp(r'^\d{6,}$').hasMatch(segment)) return true;
  return segment.length >= 8 &&
      RegExp(r'\d').hasMatch(segment) &&
      RegExp(r'[A-Za-z]').hasMatch(segment);
}

/// A page's path as a report may carry it: every segment that holds an email
/// address or a phone number, or that names one record, redacted.
String scrubPath(String pathname) =>
    _scrubPathSegments(pathname, _isIdentifierSegment);

// ---- free text -------------------------------------------------------------

final RegExp _absoluteUrl = RegExp(
  r'''(?:https?|wss?):\/\/[^\s"'<>`]+''',
  caseSensitive: false,
);
final RegExp _bearer = RegExp(
  r'\b(Bearer|Basic)\s+([A-Za-z0-9._~+/=-]+)',
  caseSensitive: false,
);
final RegExp _phone = RegExp(r'\+\d[\d\s().-]{6,}\d');
final RegExp _encodedPhone = RegExp(r'%2[Bb]\d(?:[\d().-]|\s|%20|\+){6,}\d');

bool _isAlpha(String c) {
  if (c.isEmpty) return false;
  final lower = c.codeUnitAt(0) | 0x20;
  return c.codeUnitAt(0) < 0x80 && lower >= 0x61 && lower <= 0x7a;
}

bool _isDigit(String c) =>
    c.isNotEmpty && c.codeUnitAt(0) >= 0x30 && c.codeUnitAt(0) <= 0x39;

/// The character at [index], or `''` outside [text].
String _at(String text, int index) =>
    index >= 0 && index < text.length ? text[index] : '';

/// Letters beyond ASCII count too, so `zoë@exämple.com` is an address.
bool _isWide(String c) => c.isNotEmpty && c.codeUnitAt(0) > 0x7f;
bool _isDomainChar(String c) =>
    _isAlpha(c) || _isDigit(c) || c == '.' || c == '-' || _isWide(c);
bool _isLocalChar(String c) =>
    _isDomainChar(c) || c == '_' || c == '%' || c == '+';

/// Where the address whose `@` (of [width] characters) is at [at] ends, or -1.
int _addressEnd(String text, int at, int width) {
  var end = at + width;
  while (end < text.length && _isDomainChar(text[end])) {
    end += 1;
  }
  for (var dot = end - 3; dot > at + width; dot -= 1) {
    if (text[dot] == '.' &&
        _isAlpha(text[dot + 1]) &&
        _isAlpha(text[dot + 2])) {
      var after = dot + 3;
      while (after < end && _isAlpha(text[after])) {
        after += 1;
      }
      return after;
    }
  }
  return -1;
}

/// [text] with every email address redacted, found by scanning out from each
/// `@` (or encoded `%40`), so a hostile message cannot make it slow.
String _redactEmails(String text) {
  final out = StringBuffer();
  var kept = 0;
  var search = 0;
  var plain = -2;
  var encoded = -2;
  // A scan back stops where the previous candidate ended.
  var floor = 0;
  var resume = 0;
  while (true) {
    if (plain != -1 && plain < search) plain = text.indexOf('@', search);
    if (encoded != -1 && encoded < search) {
      encoded = text.indexOf('%40', search);
    }
    if (plain == -1 && encoded == -1) break;
    final isEncoded = plain == -1 || (encoded != -1 && encoded < plain);
    final at = isEncoded ? encoded : plain;
    final width = isEncoded ? 3 : 1;
    search = at + width;
    final back = kept > floor ? kept : floor;
    var start = at;
    while (start > back && _isLocalChar(text[start - 1])) {
      start -= 1;
    }
    final jump = kept > resume ? kept : resume;
    if (start == back && back == floor && jump < floor) start = jump;
    floor = at + width;
    resume = width == 3 ? start : floor;
    final end = start == at ? -1 : _addressEnd(text, at, width);
    if (end == -1) continue;
    out
      ..write(text.substring(kept, start))
      ..write(scrubbedMarker);
    kept = end;
    search = end;
  }
  out.write(text.substring(kept));
  return out.toString();
}

/// [text] with every email address and international phone number redacted.
String _redactPersonal(String text) =>
    _redactEmails(text)
        .replaceAll(_phone, scrubbedMarker)
        .replaceAll(_encodedPhone, scrubbedMarker);

bool _isBase64UrlChar(String c) =>
    _isAlpha(c) || _isDigit(c) || c == '_' || c == '-';

int _runEnd(String text, int from) {
  var end = from;
  while (end < text.length && _isBase64UrlChar(text[end])) {
    end += 1;
  }
  return end;
}

/// [text] with every JWT redacted, scanned once.
String _redactJwts(String text) {
  final out = StringBuffer();
  var kept = 0;
  var search = 0;
  while (true) {
    final start = text.indexOf('eyJ', search);
    if (start == -1) break;
    search = start + 3;
    final before = _at(text, start - 1);
    if (_isAlpha(before) || _isDigit(before) || before == '_') continue;
    final header = _runEnd(text, start + 3);
    if (header > search) search = header;
    if (header - (start + 3) < 4 || _at(text, header) != '.') continue;
    final payload = _runEnd(text, header + 1);
    if (payload - (header + 1) < 4 || _at(text, payload) != '.') continue;
    final end = _runEnd(text, payload + 1);
    out
      ..write(text.substring(kept, start))
      ..write(scrubbedMarker);
    kept = end;
    search = end;
  }
  out.write(text.substring(kept));
  return out.toString();
}

String _decodedFully(String text) {
  final once = _decoded(text);
  return once.contains('%') ? _decoded(once) : once;
}

final RegExp _pieceEnd = RegExp(r'''[\s"'<>`/?&=#;,()\[\]{}]''');

/// [text] with every percent-encoded piece of a URL or path that decodes to an
/// email address or a phone number redacted.
String _redactEncodedPersonal(String text) {
  if (!text.contains('%')) return text;
  final out = StringBuffer();
  var kept = 0;
  var start = 0;
  for (var index = 0; index <= text.length; index += 1) {
    if (index < text.length && !_pieceEnd.hasMatch(text[index])) continue;
    final piece = text.substring(start, index);
    if (piece.contains('%')) {
      // Form encoding writes a space as `+`: read it both ways.
      final plain = _decodedFully(piece);
      final spaced = _decodedFully(piece.replaceAll('+', ' '));
      if ((plain != piece && _redactPersonal(plain) != plain) ||
          (spaced != piece && _redactPersonal(spaced) != spaced)) {
        out
          ..write(text.substring(kept, start))
          ..write(scrubbedMarker);
        kept = index;
      }
    }
    start = index + 1;
  }
  out.write(text.substring(kept));
  return out.toString();
}

bool _isCredentialLike(String token) =>
    token.length >= 24 ||
    RegExp(r'[\d._~+/=-]').hasMatch(token) ||
    RegExp('[A-Z]').hasMatch(token.substring(1));

bool _isNameChar(String c) =>
    _isAlpha(c) || _isDigit(c) || c == '_' || c == '-' || c == '.';
bool _isQuote(String c) => c == '"' || c == "'";
bool _isBlank(String c) => c == ' ' || c == '\t';

const Set<String> _valueEnd = <String>{
  ' ', '\t', '\n', '\r', '&', '"', "'", '<', '>', ',', ';', '}', ']', ')', //
};
const Set<String> _lineEnd = <String>{'\n', '\r', '"', "'"};

/// The name written just before [index] (an `=` or `:`).
String _nameBefore(String text, int index, int floor) {
  var end = index;
  while (end > floor && _isBlank(text[end - 1])) {
    end -= 1;
  }
  final quoted = end > floor && _isQuote(text[end - 1]);
  if (quoted) end -= 1;
  // An escaped quote, as JSON inside a string writes it.
  if (quoted && end > floor && text[end - 1] == r'\') end -= 1;
  var start = end;
  while (start > floor && _isNameChar(text[start - 1])) {
    start -= 1;
  }
  return text.substring(start, end);
}

/// How far a secret's value runs when it is not quoted or an array.
enum _Reach { token, header, line }

int _tokenEnd(String text, int from) {
  var end = from;
  while (end < text.length && !_valueEnd.contains(text[end])) {
    end += 1;
  }
  return end;
}

int _plainEnd(String text, int start, _Reach reach) {
  if (reach == _Reach.line) {
    var end = start;
    while (end < text.length && !_lineEnd.contains(text[end])) {
      end += 1;
    }
    while (end > start && _isBlank(text[end - 1])) {
      end -= 1;
    }
    return end;
  }
  final end = _tokenEnd(text, start);
  // `Token abc123`: a scheme word, then the credential.
  if (reach != _Reach.header ||
      !RegExp(r'^[A-Za-z]+$').hasMatch(text.substring(start, end)) ||
      _at(text, end) != ' ') {
    return end;
  }
  final credential = _tokenEnd(text, end + 1);
  return credential > end + 1 ? credential : end;
}

/// Where the value after a separator at [index] starts and ends, or null.
({int start, int end})? _valueAfter(String text, int index, _Reach reach) {
  var start = index + 1;
  while (start < text.length && _isBlank(text[start])) {
    start += 1;
  }
  final escaped = _at(text, start) == r'\' && _isQuote(_at(text, start + 1));
  if (escaped) start += 1;
  final quote = _isQuote(_at(text, start)) ? text[start] : null;
  if (quote != null) start += 1;
  int end;
  if (quote != null) {
    end = start;
    while (end < text.length && text[end] != '\n') {
      if (text[end] == quote && (!escaped || text[end - 1] == r'\')) break;
      end += 1;
    }
    if (escaped && _at(text, end - 1) == r'\') end -= 1;
  } else if (_at(text, start) == '[') {
    end = start;
    while (end < text.length && text[end] != ']' && text[end] != '\n') {
      end += 1;
    }
    if (_at(text, end) == ']') end += 1;
  } else {
    end = _plainEnd(text, start, reach);
  }
  return end <= start ? null : (start: start, end: end);
}

/// [text] with the value of every secret written as `name=value`,
/// `"name": "value"` or `name: value` redacted.
String _redactAssignments(String text) {
  final out = StringBuffer();
  var kept = 0;
  for (var index = 0; index < text.length; index += 1) {
    final separator = text[index];
    if (separator != '=' && separator != ':') continue;
    final name = _nameBefore(text, index, kept);
    if (name.isEmpty || !isSecretParameter(name)) continue;
    final lower = name.toLowerCase();
    if (separator == ':' && _everydayNames.contains(lower)) continue;
    final reach = lower.endsWith('authorization')
        ? _Reach.header
        : (separator == ':' ? _Reach.line : _Reach.token);
    final value = _valueAfter(text, index, reach);
    if (value == null) continue;
    final written = text.substring(value.start, value.end).toLowerCase();
    // Already redacted by an earlier pass.
    if (written == scrubbedMarker ||
        written == 'bearer $scrubbedMarker' ||
        written == 'basic $scrubbedMarker') {
      index = value.end - 1;
      continue;
    }
    out
      ..write(text.substring(kept, value.start))
      ..write(scrubbedMarker);
    kept = value.end;
    index = value.end - 1;
  }
  out.write(text.substring(kept));
  return out.toString();
}

/// [text] with every absolute URL scrubbed, and every bearer or basic
/// credential, JWT, named secret, email address and international phone number
/// redacted.
String scrubText(String text) {
  final withoutCredentials = text
      .replaceAllMapped(_absoluteUrl, (m) => scrubUrl(m[0]!))
      .replaceAllMapped(_bearer, (m) {
        final scheme = m[1]!;
        return scheme == 'Bearer' ||
                scheme == 'Basic' ||
                _isCredentialLike(m[2]!)
            ? '$scheme $scrubbedMarker'
            : m[0]!;
      });
  return _redactPersonal(
    _redactEncodedPersonal(_redactAssignments(_redactJwts(withoutCredentials))),
  );
}
