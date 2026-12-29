/// Flutter-web transport. The standard path is `fetch` with the Authorization
/// header; the unload path is `navigator.sendBeacon`, which cannot set headers,
/// so the write key travels in the query string per the wire contract.
library;

import 'dart:convert';
import 'dart:js_interop';

import 'types.dart';

/// Bytes a browser lets a `keepalive` request carry, with some spare; a larger
/// one is refused outright.
const int _keepaliveLimit = 60000;

@JS('fetch')
external JSPromise<_Response> _fetch(JSString url, _Init init);

extension type _Response._(JSObject _) implements JSObject {
  external int get status;
}

extension type _Init._(JSObject _) implements JSObject {
  external factory _Init({
    String method,
    String body,
    JSAny headers,
    bool keepalive,
  });
}

@JS('Headers')
extension type _Headers._(JSObject _) implements JSObject {
  external factory _Headers();
  external void set(String name, String value);
}

@JS('navigator.sendBeacon')
external bool _sendBeacon(String url, String body);

class _WebTransport implements HttpTransport {
  @override
  Future<int> post({
    required String url,
    required Map<String, String> headers,
    required String body,
  }) async {
    final sent = _Headers();
    headers.forEach((name, value) => sent.set(name, value));
    // A rejected fetch throws, which the sink treats as transient.
    final response = await _fetch(
      url.toJS,
      _Init(
        method: 'POST',
        body: body,
        headers: sent,
        keepalive: utf8.encode(body).length <= _keepaliveLimit,
      ),
    ).toDart;
    return response.status;
  }

  @override
  bool beacon({required String url, required String body}) {
    try {
      return _sendBeacon(url, body);
    } catch (_) {
      // No beacon here: the sink falls back to a request.
      return false;
    }
  }
}

HttpTransport createPlatformTransport() => _WebTransport();
