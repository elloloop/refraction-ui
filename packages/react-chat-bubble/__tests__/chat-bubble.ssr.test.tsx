import { describe, expect, it } from 'vitest'
import * as React from 'react'
import { renderToStaticMarkup } from 'react-dom/server'
import { ChatAttachmentView, ChatBubble, type ChatAttachment } from '../src/index.js'

const render = (ui: React.ReactElement) => renderToStaticMarkup(ui)
const count = (html: string, part: string) => html.split(part).length - 1

const photo = (id: string): ChatAttachment => ({ id, name: `${id}.png`, url: `https://example.com/${id}.png`, type: 'image/png' })
const file: ChatAttachment = { id: 'f', name: 'plan.pdf', url: 'https://example.com/plan.pdf', type: 'application/pdf', size: 2048 }

describe('ChatBubble', () => {
  it('stands at the start in a quiet colour, and at the end in the primary one', () => {
    const incoming = render(<ChatBubble text="Hello" />)
    expect(incoming).toContain('justify-start')
    expect(incoming).toContain('bg-[var(--rfr-chat-bubble-bg,hsl(var(--muted)))]')
    expect(incoming).not.toContain('data-outgoing')

    const outgoing = render(<ChatBubble text="Hello" outgoing />)
    expect(outgoing).toContain('data-outgoing="true"')
    expect(outgoing).toContain('justify-end')
    expect(outgoing).toContain('bg-[var(--rfr-chat-bubble-bg,hsl(var(--primary)))]')
  })

  it('names the writer and says the time', () => {
    const html = render(<ChatBubble text="Hello" authorName="Ada" createdAt={new Date(2026, 0, 5, 9, 5)} />)
    expect(html).toContain('>Ada</div>')
    expect(html).toMatch(/<time dateTime="2026-01-0[^"]+"[^>]*>09:05<\/time>/i)
  })

  it.each([
    ['sending', 'Sending'],
    ['sent', 'Sent'],
    ['delivered', 'Delivered'],
    ['read', 'Read'],
    ['failed', 'Not sent'],
  ] as const)('says that its own message is %s, and not that of others', (status, label) => {
    expect(render(<ChatBubble text="Hello" outgoing status={status} />)).toContain(`aria-label="${label}"`)
    expect(render(<ChatBubble text="Hello" status={status} />)).not.toContain('<svg')
  })

  it('never gets wider than the room there is', () => {
    expect(render(<ChatBubble text="Hello" />)).toContain('max-width:min(100%, 320px)')
    expect(render(<ChatBubble text="Hello" maxWidth="20rem" />)).toContain('max-width:min(100%, 20rem)')
  })

  it('shows one to three emoji alone without a bubble', () => {
    const html = render(<ChatBubble text="🎉 🎉" outgoing createdAt={new Date()} />)
    expect(html).toContain('🎉🎉')
    expect(html).not.toContain('--rfr-chat-bubble-bg')
    expect(html).toContain('--rfr-chat-bubble-footer-bg')
    expect(render(<ChatBubble text="🎉 done" />)).toContain('--rfr-chat-bubble-bg')
    expect(render(<ChatBubble text="🎉" attachments={[file]} />)).toContain('--rfr-chat-bubble-bg')
  })

  it('fetches nothing for emoji unless asked to', () => {
    expect(render(<ChatBubble text="🎉" />)).not.toContain('<img')
    const drawn = render(<ChatBubble text="🎉" emojiArtwork twemojiBaseUrl="/emoji" />)
    expect(drawn).toContain('src="/emoji/')
    // The pictures say nothing to a screen reader.
    expect(drawn).toContain('<span class="sr-only">🎉</span>')
  })

  it('shows a sticker in place of everything else', () => {
    const sticker = { id: 's', label: 'Party', kind: 'svg', source: '<svg viewBox="0 0 8 8"><animate dur="1s"/><script>alert(1)</script></svg>' } as const
    const html = render(<ChatBubble sticker={sticker} text="Hello" attachments={[file]} />)
    expect(html).toContain('alt="Party"')
    expect(html).not.toContain('Hello')
    expect(html).not.toContain('plan.pdf')
    // As a picture, what is in it cannot run.
    expect(html).not.toContain('<script')
    expect(html).toMatch(/<source media="\(prefers-reduced-motion: reduce\)" srcSet="data:image\/svg\+xml[^"]+"/i)
    expect(render(<ChatBubble sticker={{ ...sticker, kind: 'lottie', source: '{}' }} />)).toContain('>Party</div>')
    expect(render(<ChatBubble sticker={sticker} stickerRenderer={({ id }) => <i>{id}</i>} />)).toContain('<i>s</i>')
  })

  it('puts the pictures together, before the files and the words', () => {
    const html = render(<ChatBubble text="From today" attachments={[file, photo('a'), photo('b'), photo('c')]} />)
    expect(count(html, 'aspect-square')).toBe(2)
    expect(count(html, 'aspect-[2/1]')).toBe(1)
    expect(html.indexOf('a.png')).toBeLessThan(html.indexOf('plan.pdf'))
    expect(html.indexOf('plan.pdf')).toBeLessThan(html.indexOf('From today'))
  })

  it('leaves no picture out where nothing else can show it', () => {
    const five = ['a', 'b', 'c', 'd', 'e'].map(photo)
    expect(count(render(<ChatBubble attachments={five} />), '<img')).toBe(5)
    const html = render(<ChatBubble attachments={five} onAttachmentClick={() => {}} />)
    expect(count(html, '<img')).toBe(4)
    expect(html).toContain('>+1</span>')
  })
})

describe('ChatAttachmentView', () => {
  it('is a link that opens in a new tab', () => {
    const html = render(<ChatAttachmentView attachment={file} />)
    expect(html).toMatch(/^<a [^>]*href="https:\/\/example.com\/plan.pdf"/)
    expect(html).toContain('rel="noopener noreferrer"')
    expect(html).toContain('(opens in a new tab)')
    expect(html).toContain('plan.pdf')
    expect(html).toContain('2 KB')
  })

  it('offers no download where there is nothing to open', () => {
    const local = { ...file, url: 'javascript:alert(1)' }
    const html = render(<ChatAttachmentView attachment={local} />)
    expect(html).toMatch(/^<span /)
    expect(html).not.toContain('javascript:')
    expect(html).not.toContain('M12 3v12')
    expect(render(<ChatAttachmentView attachment={local} onClick={() => {}} />)).toMatch(/^<button [^>]*type="button"/)
  })

  it('names a picture, a video and a sound', () => {
    expect(render(<ChatAttachmentView attachment={photo('a')} />)).toContain('alt="a.png"')
    const video = render(<ChatAttachmentView attachment={{ ...file, name: 'a.mp4', type: 'video/mp4' }} />)
    expect(video).toContain('>a.mp4, </span>')
    expect(video).toContain('2 KB')
    const sound = render(<ChatAttachmentView attachment={{ ...file, name: 'a.ogg', type: 'audio/ogg' }} />)
    expect(sound).toContain('>a.ogg, </span>')
    expect(render(<ChatAttachmentView attachment={{ ...file, name: 'a.ogg', type: 'audio/ogg', size: undefined }} />)).toContain('>a.ogg</span>')
  })

  it('takes a picture of your own', () => {
    const html = render(<ChatAttachmentView attachment={photo('a')} renderImage={({ id }) => <b>{id}</b>} />)
    expect(html).toContain('<b>a</b>')
    expect(html).toContain('role="img" aria-label="a.png"')
    expect(html).not.toContain('<img')
  })

  it('is a picture of the width it is given, and a file as wide as its name', () => {
    expect(render(<ChatAttachmentView attachment={photo('a')} />)).toContain('style="width:320px;max-width:100%"')
    expect(render(<ChatAttachmentView attachment={file} />)).not.toContain('style=')
  })

  it('follows the text of a filled bubble', () => {
    const html = render(<ChatAttachmentView attachment={file} onFilledBubble />)
    expect(html).toContain('data-filled="true"')
    expect(html).not.toContain('hsl(var(--card))')
  })
})
