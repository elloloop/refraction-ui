import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import {
  EmojiPicker,
  STARTER_STICKER_SET,
  nativeEmojiRenderer,
  twemojiRenderer,
} from '../src/index.js'

const render = (ui: React.ReactElement) => renderToString(ui)

describe('EmojiPicker render seam (SSR)', () => {
  it('renders uniform Twemoji <img> glyphs by default', () => {
    const html = render(<EmojiPicker />)
    expect(html).toContain('<img')
    expect(html).toContain('twemoji')
    expect(html).toContain('.svg')
    expect(html).toContain('loading="lazy"')
  })

  it('honours a custom self-hosted Twemoji base url', () => {
    const html = render(<EmojiPicker twemojiBaseUrl="https://assets.example.com/emoji" />)
    expect(html).toContain('https://assets.example.com/emoji/')
  })

  it('swaps to native glyphs via the emojiRenderer seam', () => {
    const html = render(<EmojiPicker emojiRenderer={nativeEmojiRenderer} />)
    // Native path paints the glyph as text, not an <img>.
    expect(html).not.toContain('<img')
  })

  it('exposes twemojiRenderer as a reusable seam function', () => {
    const node = twemojiRenderer({
      emoji: '\u{1F600}',
      name: 'grinning face',
      category: 'smileys',
      keywords: ['happy'],
      shortcode: 'grinning_face',
    })
    const html = renderToString(node as React.ReactElement)
    expect(html).toContain('1f600.svg')
  })
})

describe('EmojiPicker structure (SSR)', () => {
  it('renders a search box and category tablist', () => {
    const html = render(<EmojiPicker />)
    expect(html).toContain('role="searchbox"')
    expect(html).toContain('role="tablist"')
  })

  it('has the name its dialog role points at', () => {
    const html = render(<EmojiPicker />)
    const id = /aria-labelledby="([^"]+)"/.exec(html)?.[1]
    expect(html).toContain(`id="${id}" class="sr-only">Emoji picker<`)
  })

  it('draws the tabs through the same render seam as the emoji below them', () => {
    const draw = (icon?: string) =>
      render(
        <EmojiPicker
          emojiRenderer={(entry) => `<${entry.shortcode}>`}
          stickerSets={[{ ...STARTER_STICKER_SET, icon }]}
        />,
      )
    expect(draw()).toMatch(/role="tab"[^>]*aria-label="Flags"[^>]*><span>&lt;[^&]*flag/)
    expect(draw()).toMatch(/role="tab"[^>]*aria-label="Stickers"[^>]*><span>&lt;star&gt;/)
    expect(draw('🚀')).toMatch(/role="tab"[^>]*aria-label="Stickers"[^>]*><span>&lt;rocket&gt;/)
  })

  it('has a sticker tab where a picked sticker is told of, or where it is given sets', () => {
    const tab = 'aria-label="Stickers"'
    expect(render(<EmojiPicker />)).not.toContain(tab)
    expect(render(<EmojiPicker onStickerSelect={() => {}} />)).toContain(tab)
    expect(render(<EmojiPicker onStickerSelect={() => {}} stickerSets={[]} />)).not.toContain(tab)
    expect(render(<EmojiPicker stickerSets={[STARTER_STICKER_SET]} />)).toContain(tab)
  })

  it('puts attributes of its own on the panel, and takes another name', () => {
    const html = render(<EmojiPicker id="emoji" data-testid="panel" aria-label="Reactions" />)
    const panel = /^<div[^>]*>/.exec(html)![0]
    expect(panel).toContain('id="emoji"')
    expect(panel).toContain('data-testid="panel"')
    expect(panel).toContain('aria-label="Reactions"')
    expect(panel).not.toContain('aria-labelledby')
  })

  it('renders recents when provided', () => {
    const html = render(
      <EmojiPicker
        recentEmojis={[
          {
            emoji: '\u{1F525}',
            name: 'fire',
            category: 'symbols',
            keywords: ['fire'],
            shortcode: 'fire',
          },
        ]}
      />,
    )
    expect(html).toContain('Recent')
  })
})

describe('Unicode text rendering', () => {
  it('renders private Unicode natively by default with no artwork URLs', async () => {
    const { EmojiText } = await import('../src/index.js')
    const html = render(<EmojiText text={'Private <script>🔥</script> 👨‍👩‍👧‍👦'} />)
    expect(html).toContain('Private &lt;script&gt;🔥&lt;/script&gt; 👨‍👩‍👧‍👦')
    expect(html).not.toContain('<img')
    expect(html).not.toContain('cdn.jsdelivr.net')
  })

  it('keeps unsupported clusters native and supported artwork exact', async () => {
    const { EmojiText } = await import('../src/index.js')
    const html = render(<EmojiText text={'Hi 🔥 ❤️‍🔥 🇬🇧 1️⃣ 👍🏽 ✈︎'} emojiArtwork />)
    expect(html).toContain('2764-fe0f-200d-1f525.svg')
    expect(html).toContain('1f1ec-1f1e7.svg')
    expect(html).toContain('31-20e3.svg')
    expect(html).toContain('👍🏽')
    expect(html).not.toContain('1f44d.svg')
    expect(html).not.toContain('2708.svg')
    expect(html).not.toContain('alt="🔥"')
  })
  it('does not request an unsupported modifier sequence from the picker renderer', () => {
    expect(twemojiRenderer({ emoji: '👍🏽', name: 'thumbs up', category: 'people', keywords: [], shortcode: '' })).toBe('👍🏽')
  })
})
