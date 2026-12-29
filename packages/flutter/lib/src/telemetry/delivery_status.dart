/// What a collector's answer means, on every platform.
library;

import 'types.dart';

/// How long one request may take.
const Duration requestTimeout = Duration(seconds: 30);

const Set<int> _retryable = <int>{408, 429, 500, 502, 503, 504};

/// The [Delivery] of an HTTP [status] with its `retry-after` header.
Delivery deliveryOf(int status, String? retryAfter) {
  if (status >= 200 && status < 300) return const Delivery(taken: true);
  final seconds = retryAfter?.trim() ?? '';
  return Delivery(
    taken: false,
    retryable: _retryable.contains(status),
    retryAfter: RegExp(r'^\d+$').hasMatch(seconds)
        ? Duration(seconds: int.parse(seconds))
        : null,
  );
}
