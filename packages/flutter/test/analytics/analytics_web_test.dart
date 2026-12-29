@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/analytics.dart';
import 'package:refraction_ui/src/analytics/http_transport.dart';
import 'package:refraction_ui/src/analytics/page.dart';

void main() {
  test('values are kept by the browser', () {
    final store = resolveStorage();
    store.set('k', 'v; a=1');
    expect(resolveStorage().get('k'), 'v; a=1');
    store.remove('k');
    expect(resolveStorage().get('k'), isNull);
  });

  test('an event says which page it happened on', () {
    final page = readPage()!;
    expect(page.url, startsWith('http'));
    expect(page.path, startsWith('/'));
  });

  test('a request answers with its status and a beacon is accepted', () async {
    final transport = resolveHttpTransport();
    final url = Uri.base.resolve('/no-collector').toString();
    final status = await transport.post(
      url: url,
      headers: <String, String>{'content-type': 'application/json'},
      body: '{}',
    );
    expect(status, greaterThanOrEqualTo(200));
    // Larger than a browser carries with `keepalive`.
    expect(
      await transport.post(url: url, headers: {}, body: 'x' * 100000),
      status,
    );
    expect(transport.beacon(url: url, body: '{}'), isTrue);
  });
}
