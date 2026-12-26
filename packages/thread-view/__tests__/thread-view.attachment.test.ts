import { describe, it, expect } from 'vitest'
import { getAttachmentHref, threadAttachmentLinkProps } from '../src/thread-view.js'
import { threadAttachmentLinkStyles } from '../src/thread-view.styles.js'

describe('getAttachmentHref', () => {
  it.each([
    'https://example.com/a.pdf',
    'http://example.com/a.pdf',
    'HTTPS://example.com/a.pdf',
    '//cdn.example.com/a.pdf',
    '/files/a.pdf',
    'files/a.pdf',
    '../a.pdf',
    '?file=a',
    '/files/note: draft.pdf',
  ])('links to %s', (url) => {
    expect(getAttachmentHref(url)).toBe(url)
  })

  it.each([
    'javascript:alert(1)',
    'JavaScript:alert(1)',
    ' javascript:alert(1)',
    'java\nscript:alert(1)',
    'java\tscript:alert(1)',
    '\u0001javascript:alert(1)',
    'data:text/html,<script>alert(1)</script>',
    'vbscript:msgbox(1)',
    'file:///etc/passwd',
    'blob:https://example.com/1',
    'mailto:a@example.com',
    'ftp://example.com/a.pdf',
    'https://',
  ])('does not link to %j', (url) => {
    expect(getAttachmentHref(url)).toBeUndefined()
  })

  it.each([undefined, '', '  ', '#', '#files'])('does not link to the page itself: %j', (url) => {
    expect(getAttachmentHref(url)).toBeUndefined()
  })

  it('leaves out the space around an address', () => {
    expect(getAttachmentHref(' https://example.com/a.pdf\n')).toBe('https://example.com/a.pdf')
  })
})

describe('an attachment that opens', () => {
  it('opens in a tab that cannot reach back', () => {
    expect(threadAttachmentLinkProps.target).toBe('_blank')
    expect(threadAttachmentLinkProps.rel.split(' ')).toContain('noopener')
  })

  it('has a focus ring, and holds still for a reader who asked for less motion', () => {
    expect(threadAttachmentLinkStyles).toContain(
      'focus-visible:[outline:2px_solid_var(--rfr-thread-view-ring,hsl(var(--ring)))]',
    )
    expect(threadAttachmentLinkStyles).toContain('motion-reduce:transition-none')
  })
})
