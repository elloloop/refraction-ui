/// A platform with neither `dart:io` nor a browser cannot send.
library;

import 'types.dart';

/// Bytes a closing app may have in flight; null is no limit.
const int? keepaliveBudget = null;

/// Always refuses.
Future<Delivery> deliver(
  String url,
  String body, {
  required bool keepalive,
}) async => const Delivery(taken: false);

/// The page's address, on the web.
({String origin, String pathname})? pageLocation() => null;

/// The browser's user agent, on the web.
String? userAgent() => null;
