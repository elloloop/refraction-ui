/// `dart:io` delivery: a POST with no cookies and a bounded wait.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'delivery_status.dart';
import 'types.dart';

/// Bytes a closing app may have in flight; only a browser limits them.
const int? keepaliveBudget = null;

/// POSTs [body] to [url].
Future<Delivery> deliver(
  String url,
  String body, {
  required bool keepalive,
}) async {
  final client = HttpClient();
  try {
    Future<Delivery> post() async {
      final request = await client.postUrl(Uri.parse(url));
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.add(utf8.encode(body));
      final response = await request.close();
      await response.drain<void>();
      return deliveryOf(
        response.statusCode,
        response.headers.value(HttpHeaders.retryAfterHeader),
      );
    }

    return await post().timeout(requestTimeout);
  } on Exception {
    // Offline, refused or given up: the collector retries once or pauses.
    return const Delivery(taken: false, retryable: true);
  } finally {
    client.close(force: true);
  }
}

/// The page's address, on the web.
({String origin, String pathname})? pageLocation() => null;

/// The browser's user agent, on the web.
String? userAgent() => null;
