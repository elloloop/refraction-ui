import { existsSync } from 'node:fs'
import { createServer, type Server } from 'node:http'
import type { AddressInfo } from 'node:net'
import { join } from 'node:path'
import { afterAll, beforeAll, describe, expect, it } from 'vitest'
import { reviewResult } from '../src/commands/review.js'
import type { Io } from '../src/io.js'
import { contrast, flattenLayers, hex, over } from '../src/review/color.js'
import type { Color, Facts, Navigation, Seen, TextOnPage } from '../src/review/facts.js'
import { judge, RULES, ruleNamed, type RuleName } from '../src/review/rules.js'
import { folder, refraction } from './support.js'

const box = (x = 0, y = 0, width = 100, height = 40) => ({ x, y, width, height })
const seen = (element: string, at = box()): Seen => ({ element, box: at })
const heading = (level: number, name: string, place: Facts['headings'][number]['place'] = 'content') => ({ ...seen(`h${level} "${name}"`), level, place })

/** A page with nothing wrong with it. */
const PAGE: Facts = {
  url: 'http://localhost/orders/42',
  page: seen('the page', box(0, 0, 1280, 800)),
  touch: false,
  drawn: false,
  sideways: [],
  mains: [seen('main')],
  headings: [heading(1, 'Order 42'), heading(2, 'Lines')],
  mainActions: [],
  navigations: [],
  cards: [],
  texts: [],
  paragraphs: [],
  rows: [],
  targets: [],
  nameless: [],
  dialogs: [],
  dimmed: 0,
  tables: [],
}
const review = (facts: Partial<Facts>) => judge({ ...PAGE, ...facts })
const messages = (facts: Partial<Facts>) => review(facts).map(({ rule, message }) => `${rule}: ${message}`)

describe('the rules', () => {
  it('find nothing wrong with a page that is fine', () => {
    expect(review({})).toEqual([])
  })

  it('each send people to a guide that exists', () => {
    const missing = Object.values(RULES).filter(({ guide }) => !existsSync(join(import.meta.dirname, '../guides', guide, 'guide.md')))
    expect(missing.map(({ guide }) => guide)).toEqual([])
  })

  it('are the only ones there are', () => {
    expect(ruleNamed('one-h1')).toBe('one-h1')
    expect(() => ruleNamed('toString')).toThrow('There is no rule called toString.')
  })

  it('want one h1 outside dialogs', () => {
    expect(messages({ headings: [heading(2, 'Lines')] })).toEqual(['one-h1: It has no h1.'])
    expect(review({ headings: [heading(1, 'Orders'), heading(1, 'Acme')] })).toMatchObject([{ rule: 'one-h1', element: 'h1 "Acme"', measured: 2, message: 'The page has 2: h1 "Orders", h1 "Acme".' }])
    expect(review({ headings: [heading(1, 'Orders'), heading(1, 'New order', 'dialog')] })).toEqual([])
  })

  it('want no heading level skipped, whatever stands around the content', () => {
    expect(messages({ headings: [heading(1, 'Order 42'), heading(3, 'Menu', 'frame'), heading(2, 'Lines'), heading(4, 'Bolts')] })).toEqual(['heading-order: Level 4 comes after level 2. Make it an h3, and give it its size with a class.'])
    expect(review({ headings: [heading(1, 'A'), heading(2, 'B'), heading(3, 'C'), heading(2, 'D')] })).toEqual([])
  })

  it('want one main landmark', () => {
    expect(messages({ mains: [] })).toEqual(['main-landmark: It has no main landmark.'])
    expect(messages({ mains: [seen('main', box(0, 56)), seen('main')] })).toEqual(['main-landmark: The page has 2, the first one @0,56.'])
  })

  it('allow one main action in a region, and one in each', () => {
    const action = (name: string, region: number) => ({ ...seen(`button "${name}"`), region, regionName: `form ${region}` })
    expect(review({ mainActions: [action('Save', 0), action('Send', 1)] })).toEqual([])
    expect(review({ mainActions: [action('Save', 0), action('Send', 0)] })).toMatchObject([{ rule: 'main-actions', element: 'button "Send"', measured: 2, message: 'form 0 has 2: button "Save", button "Send". Keep one, and give the others a variant.' }])
    expect(messages({ mainActions: ['A', 'B', 'C', 'D', 'E'].map((name) => action(name, 0)) })[0]).toContain('button "C" and 2 more.')
  })

  it('want a table to have headers when it has several rows and columns', () => {
    const table = (rows: number, columns: number, headers: number) => messages({ tables: [{ ...seen('table'), rows, columns, headers }] })
    expect(table(3, 2, 0)).toEqual(['table-header: It has 3 rows and 2 columns and no header cell.'])
    expect([...table(3, 2, 2), ...table(1, 4, 0), ...table(4, 1, 0)]).toEqual([])
  })

  it('want no card in a card', () => {
    const cards = [{ ...seen('div "Totals"'), inside: -1 }, { ...seen('div "Open"'), inside: 0 }, { ...seen('div "Late"'), inside: 1 }]
    expect(review({ cards })).toMatchObject([{ element: 'div "Open"', measured: 1 }, { element: 'div "Late"', measured: 2, message: expect.stringContaining('It is inside div "Open" @0,0.') }])
  })

  it('see a dialog over a dialog, and not a date picker in one', () => {
    const dialogs = [seen('dialog "Edit"'), seen('dialog "Sure?"')]
    expect(review({ dialogs, dimmed: 2 })).toMatchObject([{ rule: 'stacked-dialogs', element: 'dialog "Sure?"', measured: 2 }])
    expect(review({ dialogs, dimmed: 1 })).toEqual([])
  })

  it('compare the heights in a row', () => {
    const row = (...heights: number[]) => messages({ rows: [heights.map((height, index) => seen(`button "${index}"`, box(index * 100, 0, 90, height)))] })
    expect(row(40, 32, 40)).toEqual(['uneven-row: It is 32 px high, beside button "2" with 40 px.'])
    expect(row(40, 39)).toEqual([])
  })

  it('measure lines of text and the size of what is read', () => {
    expect(messages({ paragraphs: [{ ...seen('p'), longestLine: 118 }, { ...seen('p'), longestLine: 88 }] })).toEqual(['long-lines: A line holds 118 characters, and about 80 is the most.'])
    const text = (size: number, characters: number): TextOnPage => ({ ...seen('p'), size, characters, weight: 400 })
    expect(messages({ texts: [text(11, 60), text(11, 3), text(12, 60)] })).toEqual(['small-text: It is 11 px, and 12 px is the least.'])
  })

  it('say how far a page or a text reaches', () => {
    expect(messages({ sideways: [{ ...PAGE.page, width: 390, content: 412, widest: seen('table "Orders"', box(16, 200)) }] })).toEqual(['sideways-scroll: Its content is 412 px wide and it has 390 px. table "Orders" @16,200 reaches furthest.'])
    const text = (cut: boolean): TextOnPage => ({ ...seen('span "Long"'), size: 14, weight: 400, characters: 4, overflow: { by: 34, of: 'button "Long"', cut } })
    expect(messages({ texts: [text(true)] })).toEqual(['text-overflow: 34 px of it are cut off by button "Long".'])
    expect(messages({ texts: [text(false)] })).toEqual(['text-overflow: It reaches 34 px out of button "Long".'])
  })

  it('name a control that has no name', () => {
    expect(review({ nameless: [seen('button')] })).toMatchObject([{ rule: 'unnamed-control', severity: 'error', guide: 'actions', element: 'button' }])
  })
})

describe('contrast', () => {
  const WHITE: Color = [255, 255, 255, 1]
  const BLACK: Color = [0, 0, 0, 1]
  const text = (color: Color, behind: Color[], size = 14, weight = 400) => messages({ texts: [{ ...seen('p'), characters: 9, size, weight, paint: { color, behind } }] })

  it('is what WCAG says', () => {
    expect(contrast(BLACK, WHITE)).toBeCloseTo(21)
    expect(contrast(WHITE, WHITE)).toBe(1)
    expect(hex(over([0, 0, 0, 0.5], WHITE))).toBe('#808080')
    expect(flattenLayers([[0, 0, 0, 0.5], [255, 255, 255, 0], WHITE])).toEqual([127.5, 127.5, 127.5, 1])
  })

  it('has to be 4.5, and 3 for large text', () => {
    expect(text([118, 118, 118, 1], [WHITE])).toEqual([])
    expect(text([119, 119, 119, 1], [WHITE])).toEqual(['low-contrast: #777777 on #ffffff is 4.47:1, and 14 px text needs 4.5:1.'])
    expect(text([119, 119, 119, 1], [WHITE], 24)).toEqual([])
    expect(text([119, 119, 119, 1], [WHITE], 19, 700)).toEqual([])
    expect(text([119, 119, 119, 1], [WHITE], 19)).toHaveLength(1)
  })

  it('counts what shows through, of the text and of what is behind it', () => {
    expect(text([0, 0, 0, 0.4], [WHITE])).toHaveLength(1)
    expect(text(BLACK, [[0, 0, 0, 0.8], WHITE])).toHaveLength(1)
  })

  it('is not judged where the background is not known', () => {
    expect(messages({ texts: [{ ...seen('p'), characters: 9, size: 14, weight: 400 }] })).toEqual([])
  })
})

describe('the size of what is pressed', () => {
  const target = (x: number, size: number, more: Partial<Facts['targets'][number]> = {}) => ({ ...seen(`button "${x}"`, box(x, 0, size, size)), area: box(x, 0, size, size), inSentence: false, ...more })

  it('may be under 24 px only with room around it', () => {
    expect(messages({ targets: [target(0, 16), target(18, 16)] })).toEqual(['small-target: It answers to 16x16 px and needs 24x24.'])
    expect(review({ targets: [target(0, 16), target(30, 16)] })).toEqual([])
    expect(review({ targets: [target(0, 24), target(24, 24)] })).toEqual([])
    expect(review({ targets: [target(0, 16), target(14, 40)] })).toHaveLength(1)
  })

  it('is not asked of a link in a sentence, or of a button in a row that is pressed too', () => {
    expect(review({ targets: [target(0, 16, { inSentence: true }), target(18, 40)] })).toEqual([])
    expect(review({ targets: [target(4, 16), target(0, 60)] })).toEqual([])
  })

  it('is 44 px for a finger, of what answers and not of what is drawn', () => {
    const targets = [target(0, 36), target(100, 36, { area: box(96, -4, 44, 44) })]
    expect(review({ targets })).toEqual([])
    expect(review({ touch: true, targets })).toMatchObject([{ rule: 'touch-target', severity: 'warning', element: 'button "0"', measured: 36 }])
    expect(review({ touch: true, targets: [target(0, 16), target(18, 16)] })).toMatchObject([{ rule: 'small-target' }])
  })
})

describe('navigation', () => {
  const navigation = (hrefs: (string | undefined)[], more: Partial<Navigation> = {}): Partial<Facts> => ({
    navigations: [{ ...seen('navigation "Main"'), destinations: hrefs.map((href, index) => ({ name: `Area ${index}`, ...(href ? { href: new URL(href, PAGE.url).href } : {}), grouped: false })), marksCurrent: true, ofApp: false, ...more }],
  })
  const areas = (total: number) => Array.from({ length: total }, (_, index) => `/area-${index}`)

  it('has at most 7 destinations on its first level', () => {
    expect(messages(navigation(areas(8)))).toEqual(['navigation-size: It has 8 on its first level, and 7 is the most. Group them, or move the rare ones out.'])
    expect(review(navigation([...areas(7), '/area-0']))).toEqual([])
    const grouped = navigation(areas(12))
    grouped.navigations![0].destinations.forEach((destination, index) => (destination.grouped = index > 4))
    expect(review(grouped)).toEqual([])
  })

  it('counts links that lead nowhere yet by their names', () => {
    expect(review(navigation(Array(8).fill('#')))).toMatchObject([{ rule: 'navigation-size', measured: 8 }])
  })

  it('is not a table of contents', () => {
    expect(review(navigation(Array.from({ length: 12 }, (_, index) => `#part-${index}`), { marksCurrent: false, ofApp: true }))).toEqual([])
  })

  it('marks the place a person is in', () => {
    const lost = (href: string, more: Partial<Navigation> = {}) => messages(navigation(['/customers', href], { marksCurrent: false, ...more }))
    expect(lost('/orders')).toEqual(['navigation-current: "Area 1" leads here and is not marked. Give the one a person is in aria-current="page".'])
    expect(lost('/orders/42/?tab=lines')).toHaveLength(1)
    expect([...lost('/orders/4'), ...lost('/'), ...lost('#'), ...lost('mailto:help@example.com')]).toEqual([])
    expect(lost('/orders', { marksCurrent: true })).toEqual([])
  })

  it('of an app marks one on every page', () => {
    expect(messages(navigation([undefined, undefined, undefined], { marksCurrent: false, ofApp: true }))).toEqual(['navigation-current: None of its 3 destinations is marked. Give the one a person is in aria-current="page".'])
  })
})

describe('the answer', () => {
  const nameless = (total: number) => Array.from({ length: total }, (_, index) => seen('button', box(index, 0)))
  const facts = { ...PAGE, nameless: nameless(3), headings: [] }

  it('says once what is alike, or all of it when asked', () => {
    expect(judge(facts)).toMatchObject([{ rule: 'unnamed-control', alike: 2 }, { rule: 'one-h1', alike: 0 }])
    expect(judge(facts, { each: true })).toHaveLength(4)
    expect(judge(facts, { only: ['one-h1'] })).toMatchObject([{ rule: 'one-h1' }])
  })

  it('names the guide once for each rule and counts everything', () => {
    const { text, data, exitCode } = reviewResult('http://localhost/', judge(facts), { pageErrors: ['It broke'] })
    expect(exitCode).toBe(1)
    expect(text).toBe(
      [
        'error unnamed-control: A control has no name for a screen reader to say. See `refraction guide actions`.\n  button @0,0 100x40: It has no text and no label. 2 more like it.',
        'warning one-h1: A page has exactly one h1, its title. See `refraction guide hierarchy-and-spacing`.\n  the page @0,0 1280x800: It has no h1.',
        'The page reported 1 error:\n  It broke',
        '3 errors and 1 warning on http://localhost/.',
      ].join('\n\n'),
    )
    expect(data).toMatchObject({ errors: 3, warnings: 1, rules: { 'unnamed-control': 3, 'one-h1': 1 }, omitted: 0 })
  })

  it('exits with 1 for a warning only when it is strict', () => {
    const warnings = judge({ ...PAGE, headings: [] })
    expect(reviewResult('', warnings).exitCode).toBe(0)
    expect(reviewResult('', warnings, { strict: true }).exitCode).toBe(1)
    expect(reviewResult('', [], { strict: true }).exitCode).toBe(0)
  })

  it('cuts a long list and says so', () => {
    const many = judge({ ...PAGE, nameless: nameless(60) }, { each: true })
    expect(reviewResult('', many).text).toContain('10 more are not listed. Narrow it with --rule, or list them with --all.')
    expect(reviewResult('', many, { all: true }).data).toMatchObject({ omitted: 0, errors: 60 })
  })

  it('refuses a rule that does not exist before it opens a browser', async () => {
    expect(await refraction(['review', 'localhost', '--rule', 'nope'], { cwd: folder() })).toMatchObject({ code: 2, err: expect.stringContaining('There is no rule called nope.\nThe rules are sideways-scroll, ') })
  })
})

const HEAD = `<!doctype html><html lang="en"><title>Shop</title><meta name="viewport" content="width=device-width, initial-scale=1">
<style>
  :root { --primary: 250 60% 45%; --card: 0 0% 100% }
  body { margin: 0; font: 14px/1.5 sans-serif; color: #222; background: #fff }
  button { height: 40px; padding: 0 16px; border: 0; background: #eee; color: #222; font: inherit }
  .main { background: hsl(var(--primary)); color: #fff }
  .card { padding: 16px; border: 1px solid #ddd; border-radius: 8px; background: hsl(var(--card)) }
  .row { display: flex; gap: 8px }
</style>`

const GOOD = `${HEAD}
<nav aria-label="Areas"><ul style="list-style: none; margin: 0; padding: 0">
  ${['Orders', 'Customers', 'Stock'].map((name, index) => `<li><a style="display: block; padding: 12px" href="/${name.toLowerCase()}"${index ? '' : ' aria-current="page"'}>${name}</a></li>`).join('')}
</ul></nav>
<main>
  <h1>Orders</h1>
  <div class="row"><button class="main">New order</button><button>Import</button><button aria-label="More"><svg width="16" height="16"></svg></button></div>
  <p style="max-width: 500px">Every order that came in since the start of the week, with the newest at the top. Press one to see what is in it and where it goes. <a href="/help">Read more</a> about it.</p>
  <p style="background: #000; color: #fff"><span style="opacity: .9">Light on dark</span></p>
  <p style="background: linear-gradient(#fff, #000); color: #888">Nobody can tell</p>
  <div style="width: 80px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap">A name that is too long for its place</div>
  <div style="overflow-x: auto"><table style="width: 3000px"><tr><th>Number</th><th>Total</th></tr><tr><td>1</td><td>20</td></tr></table></div>
  <section class="card"><h2>Late</h2><p>Two orders</p></section>
  <div role="region" aria-label="Week" style="position: relative; display: flex; height: 160px">
    ${[60, 120].map((height, index) => `<div><button class="main" style="position: absolute; left: ${index * 140}px; width: 120px; height: ${height}px">Visit ${index + 1}</button></div>`).join('')}
  </div>
  <div style="display: flex; width: 200px; border: 1px solid #888"><input type="search" aria-label="Find" style="width: 100%; height: 42px; box-sizing: border-box; border: 0"></div>
  <div style="padding: 16px"><button style="height: 20px; pointer-events: none">Open the order</button></div>
  <div style="padding: 16px"><button style="position: relative; height: 24px; padding: 0 20px">Clear<span style="position: absolute; inset: -10px"></span></button></div>
</main>`

const BAD = `${HEAD}
<nav aria-label="Areas"><ul style="list-style: none; margin: 0; padding: 0">
  ${Array.from({ length: 9 }, (_, index) => `<li><a style="display: block; padding: 12px" href="/area-${index}">Area ${index}</a></li>`).join('')}
</ul></nav>
<div>
  <h1>Orders</h1><h1>Shop</h1><h3>Late</h3>
  <form><div class="row"><button class="main">Save</button><button class="main" style="height: 30px">Send</button></div></form>
  <button id="bare"><svg width="16" height="16"></svg></button>
  <p style="color: #aaa">Pale words</p>
  <p style="font-size: 10px">Too small for anybody to read this</p>
  <p>${'Every order that came in since the start of the week. '.repeat(12)}</p>
  <div style="width: 60px; overflow: hidden; white-space: nowrap">A name that is too long for its place</div>
  <div style="width: 1500px">Wide</div>
  <table><tr><td>1</td><td>20</td></tr><tr><td>2</td><td>30</td></tr></table>
  <div class="card"><h4>Outer</h4><div class="card">Something inside it</div></div>
  <span role="button" style="display: inline-block; width: 16px; height: 16px">+</span><span role="button" style="display: inline-block; width: 16px; height: 16px">-</span>
</div>`

const DIALOGS = `${GOOD}
${['Edit', 'Sure?'].map((name) => `<div style="position: fixed; inset: 0; background: rgb(0 0 0 / .4)"></div><div role="dialog" aria-modal="true" aria-label="${name}" style="position: fixed; top: 700px; left: 900px; width: 200px; height: 80px; background: #fff"><p>${name}</p></div>`).join('')}`

describe('with a browser', () => {
  // Uses this machine's own environment, because that is where the browser is.
  const io: Partial<Io> = { env: process.env }
  let server: Server
  let address: string
  beforeAll(async () => {
    const pages: Record<string, string> = { '/orders': GOOD, '/bad': BAD, '/dialogs': DIALOGS, '/drawn': '<flutter-view></flutter-view>' }
    server = createServer((request, response) => {
      response.setHeader('content-type', 'text/html')
      if (pages[request.url ?? '']) response.end(pages[request.url ?? ''])
      else response.writeHead(404).end()
    })
    await new Promise<void>((resolve) => server.listen(0, '127.0.0.1', resolve))
    address = `127.0.0.1:${(server.address() as AddressInfo).port}`
  })
  afterAll(() => server.close())
  const run = (...args: string[]) => refraction(['review', ...args], { cwd: folder(), io })

  it('finds nothing wrong with a page that is fine', async () => {
    const { code, out } = await run(`${address}/orders`, '--strict')
    expect(out).toBe(`0 errors and 0 warnings on http://${address}/orders.`)
    expect(code).toBe(0)
  })

  it('finds each fault where it is', async () => {
    const { code, json } = await run(`${address}/bad`, '--json')
    expect(code).toBe(1)
    const everyRule = (Object.keys(RULES) as RuleName[]).filter((rule) => rule !== 'touch-target' && rule !== 'stacked-dialogs')
    expect(Object.keys(json.rules)).toEqual(everyRule)
    const element = (rule: RuleName) => json.findings.find((finding: { rule: string }) => finding.rule === rule).element
    expect(element('unnamed-control')).toBe('button#bare')
    expect(element('low-contrast')).toBe('p "Pale words"')
    expect(element('text-overflow')).toContain('A name that is too long')
    expect(element('uneven-row')).toBe('button "Send"')
  })

  it('sees a dialog over a dialog, and leaves alone what they dim', async () => {
    const { json } = await run(`${address}/dialogs`, '--json')
    expect(json.findings).toMatchObject([{ rule: 'stacked-dialogs', element: 'dialog "Sure?"', box: { x: 900, y: 700 } }])
  })

  it('asks more of what is pressed with a finger', async () => {
    const { json } = await run(`${address}/orders`, '--device', 'phone', '--rule', 'touch-target', '--json')
    expect(json).toMatchObject({ errors: 0, rules: { 'touch-target': expect.any(Number) } })
    const small = json.findings.map((finding: { element: string }) => finding.element).join()
    expect(small).toContain('New order')
    expect(small).not.toMatch(/Find|Open the order|Clear/)
  })

  it('says that it cannot measure what is drawn on a canvas', async () => {
    expect(await run(`${address}/drawn`)).toMatchObject({ code: 2, err: expect.stringContaining('`refraction screen`') })
  })
})
