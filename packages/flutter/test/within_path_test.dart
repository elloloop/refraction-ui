import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/within_path.dart';

void main() {
  for (final (path, href, within) in [
    ('/orders', '/orders', true),
    ('/orders/42', '/orders', true),
    ('/orders/42', '/orders/', true),
    ('/orders?page=2', '/orders', true),
    ('/orders#late', '/orders', true),
    ('/ordering', '/orders', false),
    ('/orders', '/orders/42', false),
    ('/', '/', true),
    ('/?from=mail', '/', true),
    ('/orders', '/', false),
    ('home', 'home', true),
    ('/orders', '', false),
    (null, '/orders', false),
  ]) {
    test('$path is ${within ? '' : 'not '}within "$href"', () {
      expect(isWithinPath(path, href), within);
    });
  }
}
