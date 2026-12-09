import { describe, it, expect } from 'vitest'
import { isSecretParameter, scrubText, scrubUrl } from '../src/scrub.js'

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
      'https://x.test/?Access_Token=redacted&X-Amz-Signature=redacted&my_api_key=c&refresh_token=redacted',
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
