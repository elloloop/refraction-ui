import { describe, it, expect } from 'vitest'
import { isSecretParameter, scrubPath, scrubText, scrubUrl } from '../src/scrub.js'

describe('scrubUrl', () => {
  it('removes credentials and redacts secret query values', () => {
    expect(
      scrubUrl('https://ada:pw@api.example.com/v1/x?token=abc&page=2&state=s1&code=c&sig=zz&q=hi'),
    ).toBe(
      'https://api.example.com/v1/x?token=redacted&page=2&state=redacted&code=redacted&sig=redacted&q=hi',
    )
  })

  it('redacts secret names case-insensitively and by fragment', () => {
    expect(
      scrubUrl('https://x.test/?Access_Token=a&X-Amz-Signature=b&my_api_key=c&refresh_token=d'),
    ).toBe(
      'https://x.test/?Access_Token=redacted&X-Amz-Signature=redacted&my_api_key=redacted&refresh_token=redacted',
    )
  })

  it('redacts secrets carried in the hash, and keeps a plain anchor', () => {
    expect(scrubUrl('https://x.test/callback#access_token=a&expires_in=3600')).toBe(
      'https://x.test/callback#access_token=redacted&expires_in=3600',
    )
    expect(scrubUrl('https://x.test/docs#section-2')).toBe('https://x.test/docs#section-2')
  })

  it('keeps a hash router\u2019s route and scrubs the parameters after it', () => {
    expect(scrubUrl('https://x.test/#/callback?code=secret&state=s&page=2')).toBe(
      'https://x.test/#/callback?code=redacted&state=redacted&page=2',
    )
  })

  it('resolves a relative URL against the page', () => {
    expect(scrubUrl('/api/thing?password=p', 'https://app.test/page')).toBe(
      'https://app.test/api/thing?password=redacted',
    )
  })

  it('keeps an unparseable URL only up to its query, without user info', () => {
    expect(scrubUrl('not a url?token=1')).toBe('not a url')
  })

  it('leaves a URL with nothing secret as it was', () => {
    expect(scrubUrl('https://x.test/a?b=1&c=2')).toBe('https://x.test/a?b=1&c=2')
  })

  it('knows the secret parameter names', () => {
    for (const name of [
      'token',
      'code',
      'state',
      'key',
      'signature',
      'sig',
      'password',
      'access_token',
      'refresh_token',
    ]) {
      expect(isSecretParameter(name)).toBe(true)
    }
    expect(isSecretParameter('page')).toBe(false)
  })
})

describe('scrubUrl on a URL carried in a parameter', () => {
  it('scrubs the secrets of a return address, its fragment too', () => {
    const raw =
      'https://a.test/auth/login/?return_to=%2Fpage%3Ftoken%3Dsecret%26x%3D1%23access_token%3Dsecret'
    const scrubbed = scrubUrl(raw)
    expect(scrubbed).not.toContain('secret')
    expect(new URL(scrubbed).searchParams.get('return_to')).toBe(
      '/page?token=redacted&x=1#access_token=redacted',
    )
  })

  it('keeps a return address with nothing secret as it was', () => {
    const raw = 'https://a.test/auth/login/?return_to=%2Fjobs%2Fnova%3Fapply%3D1'
    expect(scrubUrl(raw)).toBe(raw)
  })

  it('reads a relative return address relative to nothing, and gives it back relative', () => {
    const scrubbed = scrubUrl('https://a.test/?return_to=page%3Ftoken%3Ds')
    expect(new URL(scrubbed).searchParams.get('return_to')).toBe('/page?token=redacted')
  })

  it('keeps a protocol-relative return address absolute, on its own host', () => {
    const scrubbed = scrubUrl('https://a.test/?return_to=%2F%2Fother.test%2Fx%3Ftoken%3Ds')
    expect(new URL(scrubbed).searchParams.get('return_to')).toBe('http://other.test/x?token=redacted')
  })

  it('treats a host that only starts like the placeholder as the absolute address it is', () => {
    const scrubbed = scrubUrl(
      'https://a.test/?return_to=http%3A%2F%2Fnested.invalid.example.test%2Fx%3Ftoken%3Ds',
    )
    expect(new URL(scrubbed).searchParams.get('return_to')).toBe(
      'http://nested.invalid.example.test/x?token=redacted',
    )
  })

  it('removes user info from a nested URL that carries no parameters', () => {
    const scrubbed = scrubUrl('https://x.test/?return_to=https%3A%2F%2Fada%3Apw%40api.example.com%2F')
    expect(scrubbed).not.toContain('ada')
    expect(scrubbed).not.toContain('pw')
    expect(new URL(scrubbed).searchParams.get('return_to')).toBe('https://api.example.com/')
  })

  it('leaves a nested absolute URL with nothing to remove exactly as written', () => {
    const raw = 'https://x.test/?return_to=https%3A%2F%2Fapi.example.com'
    expect(scrubUrl(raw)).toBe(raw)
  })

  it('stays fast on a long hostile parameter value', () => {
    const hostile = `https://a.test/?next=${'%23'.repeat(100_000)}`
    const started = Date.now()
    scrubUrl(hostile)
    scrubText(`see ${hostile}`)
    expect(Date.now() - started).toBeLessThan(1_000)
  })
})

describe('scrubText', () => {
  it('scrubs URLs, bearer tokens and JWTs inside free text', () => {
    const jwt = 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.c2lnbmF0dXJl'
    expect(
      scrubText(`GET https://a.test/x?token=t failed; Authorization: Bearer abc.def ${jwt}`),
    ).toBe('GET https://a.test/x?token=redacted failed; Authorization: Bearer redacted redacted')
  })

  it('scrubs credentials whatever the case of their scheme', () => {
    expect(scrubText('Authorization: bearer abc123 and BASIC dXNlcjpwYXNz')).toBe(
      'Authorization: bearer redacted and BASIC redacted',
    )
  })

  it('scrubs email addresses and international phone numbers', () => {
    expect(
      scrubText(
        'user {"email":"pat.o+x@mail.example.co.uk","phone":"+44 7700 900123"} at +1 (555) 010-9999',
      ),
    ).toBe('user {"email":"redacted","phone":"redacted"} at redacted')
  })

  it('keeps package scopes, versions and plain numbers', () => {
    const text = 'loaded @scope/pkg 1.1.0 in 1234 ms, 3 of 12'
    expect(scrubText(text)).toBe(text)
  })
})

describe('the second review: personal data and secrets the first pass missed', () => {
  it('redacts an email address or phone number in a kept parameter, encoded or not', () => {
    expect(scrubUrl('https://x.test/cb?code=abc&email=alice@example.com&page=2')).toBe(
      'https://x.test/cb?code=redacted&email=redacted&page=2',
    )
    expect(scrubUrl('https://x.test/?email=alice%40example.com&phone=%2B44%207700%20900123')).toBe(
      'https://x.test/?email=redacted&phone=redacted',
    )
  })

  it('redacts a path segment that holds an email address or phone number, encoded or not', () => {
    expect(scrubUrl('https://x.test/users/alice%40example.com/edit')).toBe(
      'https://x.test/users/redacted/edit',
    )
    expect(scrubText('see https://x.test/users/alice@example.com now')).toBe(
      'see https://x.test/users/redacted now',
    )
    expect(scrubText('moved to /users/alice%40example.com')).toBe('moved to /users/redacted')
  })

  it('keeps a script’s address as it is: its file names are no one’s', () => {
    const script = 'https://app.test/_next/static/chunks/main-7f3a9c1e2b4d.js'
    expect(scrubUrl(script)).toBe(script)
  })

  it('redacts secrets written outside an absolute URL', () => {
    expect(scrubText('GET /oauth/callback?code=SECRET&state=s failed')).toBe(
      'GET /oauth/callback?code=redacted&state=redacted failed',
    )
    expect(scrubText('load //cdn.test/a.js?token=abc')).toBe('load //cdn.test/a.js?token=redacted')
    expect(scrubText('{"access_token":"eyJabc.def","expires":3600}')).toBe(
      '{"access_token":"redacted","expires":3600}',
    )
    expect(scrubText('login password=hunter2 rejected')).toBe('login password=redacted rejected')
    expect(scrubText('Authorization: Token 9f8e7d6c')).toBe('Authorization: redacted')
  })

  it('leaves everyday words before a bare colon alone', () => {
    expect(scrubText('error code: 500, state: open, key: name')).toBe(
      'error code: 500, state: open, key: name',
    )
  })

  it('keeps a JSON error body’s code: an everyday name is a secret only after =', () => {
    expect(scrubText('{"code":"not_found","message":"no such note"}')).toBe(
      '{"code":"not_found","message":"no such note"}',
    )
    expect(scrubText('POST /token code=abc123&state=s')).toBe('POST /token code=redacted&state=redacted')
  })

  it('knows more secret names', () => {
    for (const name of ['api-key', 'x-api-key', 'access_key', 'auth_code', 'AWS_SECRET_ACCESS_KEY']) {
      expect(isSecretParameter(name)).toBe(true)
    }
    expect(scrubUrl('https://x.test/?x-api-key=k1&auth_code=c1&page=2')).toBe(
      'https://x.test/?x-api-key=redacted&auth_code=redacted&page=2',
    )
  })

  it('redacts a credential-looking token after a scheme in any case, but not a word', () => {
    expect(scrubText('basic validation failed')).toBe('basic validation failed')
    expect(scrubText('Authorization: bearer abc123')).toBe('Authorization: bearer redacted')
  })

  it('follows a nested URL that was encoded twice', () => {
    const scrubbed = scrubUrl(
      'https://x.test/?next=https%253A%252F%252Fapi.test%252Fcb%253Ftoken%253Dsecret',
    )
    expect(scrubbed).not.toContain('secret')
  })

  it('redacts an email address with letters beyond ASCII', () => {
    expect(scrubText('from zoë@exämple.com')).toBe('from redacted')
  })

  it('stays within the stack on deeply nested URLs, redacting what is too deep to follow', () => {
    // About 24 KB of URLs each carried in the one before: the old scrubber overflowed the stack
    // here and the report was dropped.
    const url = `https://a.test/?next=${'/a?next='.repeat(3000)}x&token=deepest`
    expect(url.length).toBeGreaterThan(20_000)
    const scrubbed = scrubText(url)
    expect(scrubbed).not.toContain('deepest')
  })
})

describe('scrubPath: a page’s path as a report carries it', () => {
  it('redacts personal data and identifiers, and keeps the app’s own words', () => {
    expect(scrubPath('/users/alice@example.com/reset/7f3a9c1e2b')).toBe(
      '/users/redacted/reset/redacted',
    )
    expect(scrubPath('/notes/n-1')).toBe('/notes/n-1')
    expect(scrubPath('/orders/12345678/items')).toBe('/orders/redacted/items')
    expect(scrubPath('/settings/v2/profile')).toBe('/settings/v2/profile')
  })
})

/** The processor time scrubbing `text` takes, in microseconds: time spent waiting does not count. */
function workOf(text: string): number {
  const before = process.cpuUsage()
  scrubText(text)
  const { user, system } = process.cpuUsage(before)
  return user + system
}

/**
 * How many times the work of `short` the work of `long` is. The two are measured in turns, so both
 * meet the code as warm as the other does, and the least of each counts, so a pause in one does not.
 */
function timesTheWork(long: string, short: string): number {
  let longWork = Infinity
  let shortWork = Infinity
  for (let run = 0; run < 10; run += 1) {
    shortWork = Math.min(shortWork, workOf(short))
    longWork = Math.min(longWork, workOf(long))
  }
  return longWork / shortWork
}

describe('the risk review: what the second pass still missed', () => {
  it('redacts encoded phone numbers and twice-encoded addresses wherever they are written', () => {
    expect(scrubText('GET /api/lookup?phone=%2B447700900123 failed')).toBe('GET /api/lookup?phone=redacted failed')
    expect(scrubText('fetch /users/%2B447700900123 failed')).toBe('fetch /users/redacted failed')
    expect(scrubText('https://x.com/#/users/%2B447700900123')).toBe('https://x.com/#/users/redacted')
    expect(scrubText('https://x.com/s?%2B447700900123')).toBe('https://x.com/s?redacted')
    expect(scrubText('/users/alice%2540example.com')).toBe('/users/redacted')
  })

  it('redacts an Authorization credential even when a later part of the line was redacted', () => {
    expect(scrubText('Authorization: Token sk_live_abc123 retrying https://api.x.com/v1?sig=abc')).toBe(
      'Authorization: redacted retrying https://api.x.com/v1?sig=redacted',
    )
  })

  it('redacts secrets in escaped JSON, arrays, and after a tab', () => {
    expect(scrubText('Bad response: {\\"access_token\\":\\"ya29.abc\\",\\"password\\":\\"hunter2\\"}')).toBe(
      'Bad response: {\\"access_token\\":\\"redacted\\",\\"password\\":\\"redacted\\"}',
    )
    expect(scrubText('"token": ["a","b"]')).toBe('"token": redacted')
    expect(scrubText('password:\thunter2')).toBe('password:\tredacted')
  })

  it('knows session cookie names', () => {
    expect(scrubText('Cookie: connect.sid=s%3Aabc123')).toBe('Cookie: redacted')
    expect(scrubText('JSESSIONID=ABC123')).toBe('JSESSIONID=redacted')
    expect(scrubText('https://x/app;jsessionid=ABC123')).toBe('https://x/app;jsessionid=redacted')
  })

  it('redacts all of an address whose local part holds an encoded @', () => {
    expect(scrubText('alice%40work@example.com')).toBe('redacted')
  })

  it.each([
    ['a run of JWT openings', 'eyJ-', 50_000],
    ['a run of redacted headers', 'Authorization: redacted ', 8_000],
    ['a run of encoded at signs', '%40', 60_000],
  ])('stays linear on the inputs that made it slow: %s', { timeout: 60_000 }, (_, piece, count) => {
    // Sixteen times the text is about 16 times the work when it is linear, and 256 times when it is
    // quadratic. A ratio, and not a limit in milliseconds, so a slow or busy machine cannot fail it.
    expect(timesTheWork(piece.repeat(count), piece.repeat(count / 16))).toBeLessThan(64)
  })
})

describe('the risk review, second round', () => {
  it('redacts a form-encoded phone number, and one whose plus alone is encoded', () => {
    expect(scrubText('phone=%2B44+7700+900123')).toBe('phone=redacted')
    expect(scrubText('call %2B44 7700 900123 now')).toBe('call redacted now')
  })

  it('redacts a secret value that merely ends in an earlier redaction', () => {
    expect(scrubText('"credentials": "admin:hunter2 Bearer xyz"')).toBe('"credentials": "redacted"')
  })
})

describe('the scrubber stack review: the gaps it left', () => {
  it('redacts every cookie on a Cookie or Set-Cookie line, to its end', () => {
    expect(scrubText('Cookie: theme=dark; remember_me=SECRETVALUE\nnext line')).toBe(
      'Cookie: redacted\nnext line',
    )
    expect(scrubText('Set-Cookie: sid=abc123; Path=/; HttpOnly')).toBe('Set-Cookie: redacted')
    expect(scrubText('{"header": "Cookie: a=1; b=2", "status": 401}')).toBe(
      '{"header": "Cookie: redacted", "status": 401}',
    )
  })

  it('redacts a secret written after a colon to the end of its line, spaces and all', () => {
    expect(scrubText('password: correct horse battery staple')).toBe('password: redacted')
    expect(scrubText('token: abc def\nstatus: 401')).toBe('token: redacted\nstatus: 401')
  })

  it('knows pw, pass, pin and passphrase, and reads the everyday ones only after =', () => {
    expect(scrubText('login pw=hunter2 pass=s3cret pin=1234 passphrase=open')).toBe(
      'login pw=redacted pass=redacted pin=redacted passphrase=redacted',
    )
    expect(scrubText('passphrase: open sesame')).toBe('passphrase: redacted')
    expect(scrubText('pass: true, pin: 2, pw: 3')).toBe('pass: true, pin: 2, pw: 3')
    expect(isSecretParameter('my_passphrase')).toBe(true)
  })
})
