import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// The cases of the web scrubber's own tests: the same text must leave both.
void main() {
  test('scrubs as the web library does', () {
    expect(
      scrubUrl(
        'https://ada:pw@api.example.com/v1/x?token=abc&page=2&state=s1&code=c&sig=zz&q=hi',
      ),
      'https://api.example.com/v1/x?token=redacted&page=2&state=redacted&code=redacted&sig=redacted&q=hi',
    );
    expect(
      scrubUrl(
        'https://x.test/?Access_Token=a&X-Amz-Signature=b&my_api_key=c&refresh_token=d',
      ),
      'https://x.test/?Access_Token=redacted&X-Amz-Signature=redacted&my_api_key=redacted&refresh_token=redacted',
    );
    expect(
      scrubUrl('https://x.test/callback#access_token=a&expires_in=3600'),
      'https://x.test/callback#access_token=redacted&expires_in=3600',
    );
    expect(
      scrubUrl('https://x.test/docs#section-2'),
      'https://x.test/docs#section-2',
    );
    expect(
      scrubUrl('https://x.test/#/callback?code=secret&state=s&page=2'),
      'https://x.test/#/callback?code=redacted&state=redacted&page=2',
    );
    expect(
      scrubUrl('/api/thing?password=p', 'https://app.test/page'),
      'https://app.test/api/thing?password=redacted',
    );
    expect(scrubUrl('not a url?token=1'), 'not a url');
    expect(scrubUrl('https://x.test/a?b=1&c=2'), 'https://x.test/a?b=1&c=2');
    expect(
      scrubText(
        'GET https://a.test/x?token=t failed; Authorization: Bearer abc.def eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.c2lnbmF0dXJl',
      ),
      'GET https://a.test/x?token=redacted failed; Authorization: Bearer redacted redacted',
    );
    expect(
      scrubText('Authorization: bearer abc123 and BASIC dXNlcjpwYXNz'),
      'Authorization: bearer redacted and BASIC redacted',
    );
    expect(
      scrubText(
        'user {"email":"pat.o+x@mail.example.co.uk","phone":"+44 7700 900123"} at +1 (555) 010-9999',
      ),
      'user {"email":"redacted","phone":"redacted"} at redacted',
    );
    expect(
      scrubUrl('https://x.test/cb?code=abc&email=alice@example.com&page=2'),
      'https://x.test/cb?code=redacted&email=redacted&page=2',
    );
    expect(
      scrubUrl(
        'https://x.test/?email=alice%40example.com&phone=%2B44%207700%20900123',
      ),
      'https://x.test/?email=redacted&phone=redacted',
    );
    expect(
      scrubUrl('https://x.test/users/alice%40example.com/edit'),
      'https://x.test/users/redacted/edit',
    );
    expect(
      scrubText('see https://x.test/users/alice@example.com now'),
      'see https://x.test/users/redacted now',
    );
    expect(
      scrubText('moved to /users/alice%40example.com'),
      'moved to /users/redacted',
    );
    expect(
      scrubText('GET /oauth/callback?code=SECRET&state=s failed'),
      'GET /oauth/callback?code=redacted&state=redacted failed',
    );
    expect(
      scrubText('load //cdn.test/a.js?token=abc'),
      'load //cdn.test/a.js?token=redacted',
    );
    expect(
      scrubText('{"access_token":"eyJabc.def","expires":3600}'),
      '{"access_token":"redacted","expires":3600}',
    );
    expect(
      scrubText('login password=hunter2 rejected'),
      'login password=redacted rejected',
    );
    expect(
      scrubText('Authorization: Token 9f8e7d6c'),
      'Authorization: redacted',
    );
    expect(
      scrubText('error code: 500, state: open, key: name'),
      'error code: 500, state: open, key: name',
    );
    expect(
      scrubText('{"code":"not_found","message":"no such note"}'),
      '{"code":"not_found","message":"no such note"}',
    );
    expect(
      scrubText('POST /token code=abc123&state=s'),
      'POST /token code=redacted&state=redacted',
    );
    expect(
      scrubUrl('https://x.test/?x-api-key=k1&auth_code=c1&page=2'),
      'https://x.test/?x-api-key=redacted&auth_code=redacted&page=2',
    );
    expect(scrubText('basic validation failed'), 'basic validation failed');
    expect(
      scrubText('Authorization: bearer abc123'),
      'Authorization: bearer redacted',
    );
    expect(scrubText('from zoë@exämple.com'), 'from redacted');
    expect(
      scrubPath('/users/alice@example.com/reset/7f3a9c1e2b'),
      '/users/redacted/reset/redacted',
    );
    expect(scrubPath('/notes/n-1'), '/notes/n-1');
    expect(scrubPath('/orders/12345678/items'), '/orders/redacted/items');
    expect(scrubPath('/settings/v2/profile'), '/settings/v2/profile');
    expect(
      scrubText('GET /api/lookup?phone=%2B447700900123 failed'),
      'GET /api/lookup?phone=redacted failed',
    );
    expect(
      scrubText('fetch /users/%2B447700900123 failed'),
      'fetch /users/redacted failed',
    );
    expect(
      scrubText('https://x.com/#/users/%2B447700900123'),
      'https://x.com/#/users/redacted',
    );
    expect(
      scrubText('https://x.com/s?%2B447700900123'),
      'https://x.com/s?redacted',
    );
    expect(scrubText('/users/alice%2540example.com'), '/users/redacted');
    expect(
      scrubText(
        'Authorization: Token sk_live_abc123 retrying https://api.x.com/v1?sig=abc',
      ),
      'Authorization: redacted retrying https://api.x.com/v1?sig=redacted',
    );
    expect(
      scrubText(
        'Bad response: {\\"access_token\\":\\"ya29.abc\\",\\"password\\":\\"hunter2\\"}',
      ),
      'Bad response: {\\"access_token\\":\\"redacted\\",\\"password\\":\\"redacted\\"}',
    );
    expect(scrubText('"token": ["a","b"]'), '"token": redacted');
    expect(scrubText('password:\thunter2'), 'password:\tredacted');
    expect(scrubText('Cookie: connect.sid=s%3Aabc123'), 'Cookie: redacted');
    expect(scrubText('JSESSIONID=ABC123'), 'JSESSIONID=redacted');
    expect(
      scrubText('https://x/app;jsessionid=ABC123'),
      'https://x/app;jsessionid=redacted',
    );
    expect(scrubText('alice%40work@example.com'), 'redacted');
    expect(scrubText('phone=%2B44+7700+900123'), 'phone=redacted');
    expect(scrubText('call %2B44 7700 900123 now'), 'call redacted now');
    expect(
      scrubText('"credentials": "admin:hunter2 Bearer xyz"'),
      '"credentials": "redacted"',
    );
    expect(
      scrubText('Cookie: theme=dark; remember_me=SECRETVALUE\nnext line'),
      'Cookie: redacted\nnext line',
    );
    expect(
      scrubText('Set-Cookie: sid=abc123; Path=/; HttpOnly'),
      'Set-Cookie: redacted',
    );
    expect(
      scrubText('{"header": "Cookie: a=1; b=2", "status": 401}'),
      '{"header": "Cookie: redacted", "status": 401}',
    );
    expect(
      scrubText('password: correct horse battery staple'),
      'password: redacted',
    );
    expect(
      scrubText('token: abc def\nstatus: 401'),
      'token: redacted\nstatus: 401',
    );
    expect(
      scrubText('login pw=hunter2 pass=s3cret pin=1234 passphrase=open'),
      'login pw=redacted pass=redacted pin=redacted passphrase=redacted',
    );
    expect(scrubText('passphrase: open sesame'), 'passphrase: redacted');
    expect(scrubText('pass: true, pin: 2, pw: 3'), 'pass: true, pin: 2, pw: 3');
    expect(
      scrubUrl(
        'https://a.test/auth/login/?return_to=%2Fjobs%2Fnova%3Fapply%3D1',
      ),
      'https://a.test/auth/login/?return_to=%2Fjobs%2Fnova%3Fapply%3D1',
    );
    expect(
      scrubUrl('https://x.test/?return_to=https%3A%2F%2Fapi.example.com'),
      'https://x.test/?return_to=https%3A%2F%2Fapi.example.com',
    );
    expect(
      scrubUrl('https://app.test/_next/static/chunks/main-7f3a9c1e2b4d.js'),
      'https://app.test/_next/static/chunks/main-7f3a9c1e2b4d.js',
    );
    expect(
      scrubText('loaded @scope/pkg 1.1.0 in 1234 ms, 3 of 12'),
      'loaded @scope/pkg 1.1.0 in 1234 ms, 3 of 12',
    );
  });

  test('scrubs a URL carried in a parameter', () {
    String? returnTo(String url) =>
        Uri.parse(scrubUrl(url)).queryParameters['return_to'];
    expect(
      returnTo(
        'https://a.test/auth/login/?return_to='
        '%2Fpage%3Ftoken%3Dsecret%26x%3D1%23access_token%3Dsecret',
      ),
      '/page?token=redacted&x=1#access_token=redacted',
    );
    expect(
      returnTo('https://a.test/?return_to=page%3Ftoken%3Ds'),
      '/page?token=redacted',
    );
    expect(
      returnTo('https://a.test/?return_to=%2F%2Fother.test%2Fx%3Ftoken%3Ds'),
      'http://other.test/x?token=redacted',
    );
    expect(
      returnTo(
        'https://x.test/?return_to=https%3A%2F%2Fada%3Apw%40api.example.com%2F',
      ),
      'https://api.example.com/',
    );
    expect(
      scrubUrl(
        'https://x.test/?next=https%253A%252F%252Fapi.test%252Fcb%253Ftoken%253Dsecret',
      ),
      isNot(contains('secret')),
    );
  });

  test('stays fast and within the stack on hostile text', () {
    final watch = Stopwatch()..start();
    scrubText('eyJ-' * 50000);
    scrubText('Authorization: redacted ' * 8000);
    scrubText('%40' * 60000);
    scrubUrl('https://a.test/?next=${'%23' * 100000}');
    final deep = 'https://a.test/?next=${'/a?next=' * 3000}x&token=deepest';
    expect(scrubText(deep), isNot(contains('deepest')));
    expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
  });
}
