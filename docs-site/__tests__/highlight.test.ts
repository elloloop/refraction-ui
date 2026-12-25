import { afterEach, describe, expect, it, vi } from 'vitest'
import { highlight } from '../src/components/highlight'

const css = [
  ':root {',
  '  --rfr-card-bg: hsl(var(--card) / 0.5);',
  '  --rfr-card-border: transparent;',
  '}',
  '.card { color: #fff; }',
].join('\n')

/** The colour of each piece of text, `text` to `function`, `constant` and so on. */
const colours = (html: string) =>
  [...html.matchAll(/<span style="color:var\(--code-(?:token-)?([\w-]+)\)">(.*?)<\/span>/g)].map(([, colour, text]) => ({
    colour,
    text: text.trim(),
  }))

describe('highlight', () => {
  afterEach(() => vi.restoreAllMocks())

  it('draws the same colours when the machine stalls in the middle of a line', async () => {
    const usual = await highlight(css, 'css')
    const now = Date.now()
    let calls = 0
    vi.spyOn(Date, 'now').mockImplementation(() => now + (calls++ > 12 ? 60_000 : 0))

    expect(await highlight(css, 'css')).toBe(usual)
  })

  it('gives a value in CSS a colour, and not the brackets and names around it', async () => {
    const drawn = colours(await highlight(css, 'css'))

    expect(drawn.filter(({ text }) => /[()]/.test(text)).map(({ colour }) => colour)).toEqual(['foreground', 'foreground', 'foreground'])
    expect(drawn).toContainEqual({ colour: 'function', text: 'hsl' })
    expect(drawn).toContainEqual({ colour: 'constant', text: '0.5' })
    expect(drawn).toContainEqual({ colour: 'constant', text: 'transparent' })
    expect(drawn).toContainEqual({ colour: 'constant', text: '#fff' })
  })

  it('does not colour the dot before a method', async () => {
    expect(colours(await highlight('items.map(draw)', 'tsx'))).toContainEqual({ colour: 'foreground', text: '.' })
  })

  it('shows a language it does not know as it is written', async () => {
    expect(await highlight('plain words', 'no-such-language')).toContain('plain words')
  })
})
