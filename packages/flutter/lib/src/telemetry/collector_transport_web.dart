/// Browser delivery: `fetch` with no credentials, `keepalive` for a closing
/// page.
library;

import 'dart:async';
import 'dart:js_interop';

import 'delivery_status.dart';
import 'types.dart';

/// Bytes of keepalive requests a browser allows in flight, with some spare.
const int keepaliveBudget = 60000;

@JS('fetch')
external JSPromise<_Response> _fetch(JSString url, _Init init);

extension type _Response._(JSObject _) implements JSObject {
  external int get status;
  external _Headers get headers;
}

extension type _Headers._(JSObject _) implements JSObject {
  external JSString? get(JSString name);
}

extension type _Init._(JSObject _) implements JSObject {
  external factory _Init({
    String method,
    String body,
    JSAny headers,
    bool keepalive,
    String credentials,
    JSAny signal,
  });
}

@JS('Headers')
extension type _RequestHeaders._(JSObject _) implements JSObject {
  external factory _RequestHeaders();
  external void set(String name, String value);
}

@JS('AbortController')
extension type _AbortController._(JSObject _) implements JSObject {
  external factory _AbortController();
  external JSAny get signal;
  external void abort();
}

@JS('window.location')
external _Location? get _location;

extension type _Location._(JSObject _) implements JSObject {
  external String get origin;
  external String get pathname;
}

@JS('navigator.userAgent')
external String? get _userAgent;

/// POSTs [body] to [url].
Future<Delivery> deliver(
  String url,
  String body, {
  required bool keepalive,
}) async {
  final controller = _AbortController();
  final giveUp = Timer(requestTimeout, () => controller.abort());
  try {
    final headers = _RequestHeaders()..set('content-type', 'application/json');
    final response = await _fetch(
      url.toJS,
      _Init(
        method: 'POST',
        body: body,
        headers: headers,
        keepalive: keepalive,
        credentials: 'omit',
        signal: controller.signal,
      ),
    ).toDart;
    return deliveryOf(
      response.status,
      response.headers.get('retry-after'.toJS)?.toDart,
    );
  } catch (_) {
    // A rejected fetch: offline, blocked or given up.
    return const Delivery(taken: false, retryable: true);
  } finally {
    giveUp.cancel();
  }
}

/// The page's address.
({String origin, String pathname})? pageLocation() {
  final location = _location;
  if (location == null) return null;
  return (origin: location.origin, pathname: location.pathname);
}

/// The browser's user agent.
String? userAgent() => _userAgent;
