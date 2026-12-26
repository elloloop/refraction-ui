import { describe, expect, it } from 'vitest'
import {
  formatChatTime,
  getChatAttachmentHref,
  getChatAttachmentKind,
  getChatFileKind,
  getChatImageSrc,
  getLoneEmoji,
  getStickerSrc,
  holdStickerStill,
} from '../src/index.js'

describe('attachments', () => {
  it.each([
    ['image/png', 'image'],
    ['video/mp4', 'video'],
    ['audio/ogg', 'audio'],
    ['application/pdf', 'file'],
    ['imagery', 'file'],
    ['', 'file'],
  ] as const)('%s is shown as %s', (type, kind) => {
    expect(getChatAttachmentKind({ type })).toBe(kind)
  })

  it('has the icon of its type, or else of its name', () => {
    expect(getChatFileKind({ name: 'report', type: 'application/pdf' })).toBe('pdf')
    expect(getChatFileKind({ name: 'report.pdf', type: '' })).toBe('pdf')
  })

  it('opens only at a safe address', () => {
    expect(getChatAttachmentHref('https://example.com/a.pdf')).toBe('https://example.com/a.pdf')
    expect(getChatAttachmentHref('/files/a.pdf')).toBe('/files/a.pdf')
    expect(getChatAttachmentHref('javascript:alert(1)')).toBeUndefined()
    expect(getChatAttachmentHref('data:text/html,hi')).toBeUndefined()
    expect(getChatAttachmentHref('')).toBeUndefined()
  })

  it('shows a picture that is its own address', () => {
    expect(getChatImageSrc('data:image/png;base64,AAAA')).toBe('data:image/png;base64,AAAA')
    expect(getChatImageSrc('data:text/html,hi')).toBeUndefined()
    expect(getChatImageSrc('https://example.com/a.png')).toBe('https://example.com/a.png')
  })
})

describe('getLoneEmoji', () => {
  it.each([
    ['👍', 1],
    ['❤️ 🔥', 2],
    ['👩🏽‍💻👨‍👩‍👧🇮🇳', 3],
    ['1️⃣', 1],
    ['✌🏽', 1],
  ])('%s is emoji alone', (text, count) => {
    expect(getLoneEmoji(text)).toHaveLength(count)
  })

  it.each(['', '  ', '1', '#', '©', 'ok 👍', '👍👍👍👍', '👍'.repeat(500)])('%j is text', (text) => {
    expect(getLoneEmoji(text)).toBeUndefined()
  })
})

describe('formatChatTime', () => {
  it('has two digits on both sides', () => {
    expect(formatChatTime(new Date(2026, 0, 5, 9, 5))).toBe('09:05')
    expect(formatChatTime(new Date(2026, 0, 5, 23, 59))).toBe('23:59')
  })
})

describe('stickers', () => {
  const moving =
    '<svg viewBox="0 0 8 8"><circle r="2"><animate attributeName="r" values="1;2" dur="1s"/></circle><g><animateTransform type="scale"></animateTransform><rect/></g></svg>'

  it('holds a drawing still', () => {
    expect(holdStickerStill(moving)).toBe('<svg viewBox="0 0 8 8"><circle r="2"></circle><g><rect/></g></svg>')
  })

  it('is the address of a picture', () => {
    const src = getStickerSrc('<svg viewBox="0 0 8 8"/>')
    expect(src).toMatch(/^data:image\/svg\+xml/)
    // Without its namespace, a browser does not draw it as a picture.
    expect(decodeURIComponent(src)).toContain('<svg xmlns="http://www.w3.org/2000/svg" viewBox')
    // Safe in `srcset`, where a space ends the address.
    expect(src).not.toMatch(/\s/)
  })
})
