import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'
import { builtinEnvironments } from 'vitest/environments'
import { experimental_AstroContainer as AstroContainer } from 'astro/container'
import EmojiPicker from '../dist/astro-emoji-picker/EmojiPicker.astro'

/** The Astro EmojiPicker from the meta's dist, as consumers get it: its markup, then its script in a jsdom page. */
async function render(props: Record<string, unknown>): Promise<string> {
  const container = await AstroContainer.create()
  return container.renderToString(EmojiPicker as Parameters<AstroContainer['renderToString']>[0], { props })
}

/** Loaded by path: the meta's copied sources import each other with `.ts` extensions, which only the bundler accepts. */
const CLIENT_MODULE = '../dist/astro-emoji-picker/emoji-picker-client.js'
const loadClient = () => import(/* @vite-ignore */ CLIENT_MODULE) as Promise<{ initEmojiPickers(): void }>

let teardown: (() => Promise<void>) | null = null

beforeAll(async () => {
  // Slow the first time, so not in any one test's time.
  const env = await builtinEnvironments.jsdom.setup(globalThis, { jsdom: {} })
  await env.teardown(globalThis)
  await loadClient()
}, 60_000)

afterEach(async () => {
  vi.unstubAllGlobals()
  await teardown?.()
  teardown = null
})

async function mount(props: Record<string, unknown>): Promise<HTMLElement> {
  const html = await render(props)
  const env = await builtinEnvironments.jsdom.setup(globalThis, {
    jsdom: { html: `<!doctype html><html><body>${html}</body></html>` },
  })
  teardown = () => Promise.resolve(env.teardown(globalThis))
  vi.stubGlobal('matchMedia', () => ({ matches: false }))
  const { initEmojiPickers } = await loadClient()
  initEmojiPickers()
  return document.querySelector<HTMLElement>('[data-rfr-emoji-picker]')!
}

const emoji = (glyph: string, name: string) => ({ emoji: glyph, name, category: 'activities', keywords: [name], shortcode: name })
const recentEmojis = [emoji('🎉', 'party popper'), emoji('⚽', 'soccer ball')]
const names = (picker: HTMLElement) =>
  [...picker.querySelectorAll('[data-rfr-emoji-btn]')].map((button) => button.getAttribute('aria-label'))

describe('astro-emoji-picker', () => {
  it('starts with the search it is given', async () => {
    const html = await render({ search: 'fire engine', recentEmojis })
    expect(html).toMatch(/<input[^>]*value="fire engine"/)
    expect(html).toMatch(/role="tablist"[^>]* hidden/)
    expect(html).toContain('aria-label="fire engine"')
    expect(html).not.toContain('party popper"')
  })

  it('takes a name of its own, and the emoji of the first sticker set for the tab', async () => {
    const html = await render({ 'aria-label': 'Reactions', stickerSets: [{ id: 'a', label: 'A', icon: '🚀', stickers: [] }] })
    expect(html).toMatch(/role="dialog"[^>]*aria-label="Reactions"/)
    expect(html).not.toContain('aria-labelledby')
    expect(html).toMatch(/aria-label="Stickers"[^>]*><span>🚀</)
  })

  it('leaves everything in place as one is picked, which is first on the next tab', async () => {
    const picker = await mount({ recentEmojis, maxRecent: 2 })
    const picked: unknown[] = []
    picker.addEventListener('rfr-emoji-select', (event) => picked.push((event as CustomEvent).detail))
    const before = names(picker)
    const button = picker.querySelectorAll<HTMLElement>('[data-rfr-emoji-btn]')[5]
    button.click()
    expect(picked).toEqual([expect.objectContaining({ name: before[5] })])
    expect(button.isConnected).toBe(true)
    expect(names(picker)).toEqual(before)

    picker.querySelectorAll<HTMLElement>('[role=tab]')[1].click()
    expect(names(picker).slice(0, 2)).toEqual([before[5], 'party popper'])
    expect(names(picker).slice(2)).not.toContain('soccer ball')
  }, 20_000)
})
