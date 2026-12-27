import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { searchGuides } from '../src/catalog/search.js'
import { generateGuides, type GuideOptions } from '../src/generate/guides.js'
import { pageFolder } from '../src/generate/index.js'
import { assets, folder, guideFiles, installed, refraction, sampleCatalog, sampleGuides } from './support.js'

const root = join(import.meta.dirname, '../../..')
const guidesDir = join(root, 'packages/cli/guides')
const reactLayouts = join(root, 'docs-site/src/app/layouts')
const flutterLayouts = join(root, 'packages/flutter/example/lib/layouts')

describe('the guides that ship', () => {
  const REACT = '@refraction-ui/react-'
  const { devDependencies } = JSON.parse(readFileSync(join(root, 'packages/react-meta/package.json'), 'utf8'))
  const components = Object.keys(devDependencies)
    .filter((name) => name.startsWith(REACT))
    .map((name) => name.slice(REACT.length))
    .filter((id) => existsSync(join(root, 'docs-site/src/app/components', pageFolder(id), 'page.tsx')))

  it('are complete in React, and every layout has its code', () => {
    const guides = generateGuides({ guidesDir, layoutsDir: reactLayouts, framework: 'react', components })
    expect(new Set(guides.map(({ kind }) => kind))).toEqual(new Set(['layout', 'rule']))
    // Code with no guide would never be printed.
    const written = readdirSync(reactLayouts).filter((name) => existsSync(join(reactLayouts, name, 'screen.tsx')))
    expect(written.sort()).toEqual(guides.filter(({ code }) => code).map(({ id }) => id))
  })

  it('are complete in Flutter, and every layout has its code', () => {
    const guides = generateGuides({ guidesDir, layoutsDir: flutterLayouts, framework: 'flutter' })
    expect(guides.filter(({ kind, code }) => kind === 'layout' && code?.framework !== 'flutter')).toEqual([])
  })

  it.each(['refraction-ui', 'refraction-ui-flutter'])('are the ones the skill %s sends people to', (skill) => {
    const text = readFileSync(join(root, 'packages/cli/skills', skill, 'SKILL.md'), 'utf8')
    const named = [...text.matchAll(/`refraction guide ([a-z-]+)`/g)].map(([, id]) => id)
    expect(named).toContain('product-structure')
    expect(named.filter((id) => !existsSync(join(guidesDir, id)))).toEqual([])
  })
})

describe('generateGuides', () => {
  /** What is wrong with these files, or the guides when nothing is. */
  const generate = (files: Record<string, string | undefined>, options: Partial<GuideOptions> = {}) => {
    const all = Object.entries({ ...guideFiles(), ...files }).filter((entry): entry is [string, string] => entry[1] !== undefined)
    const dir = folder(Object.fromEntries(all))
    return generateGuides({ guidesDir: join(dir, 'guides'), layoutsDir: join(dir, 'layouts'), framework: 'react', components: ['button', 'data-table'], ...options })
  }
  const LAYOUT = 'guides/order-list/guide.md'
  const RULE = 'guides/buttons/guide.md'
  const edited = (file: string, from: string, to: string) => ({ [file]: guideFiles()[file].replace(from, to) })

  it('reads the fields, the text and the code of each', () => {
    const [rule, layout] = generate({})
    expect(rule).toMatchObject({ id: 'buttons', kind: 'rule', synonyms: ['call to action', '404'], related: ['order-list'], text: expect.stringMatching(/^## The rule\n/) })
    expect(rule.code).toBeUndefined()
    expect(layout).toMatchObject({ id: 'order-list', title: 'Order list', components: ['data-table', 'button'], code: { framework: 'react', text: expect.stringContaining('export default function Screen') } })
  })

  it('takes the code of the package it is for', () => {
    expect(generate({}, { framework: 'flutter' })[1].code).toEqual({ framework: 'flutter', text: expect.stringContaining('class OrderListLayout') })
    expect(generate({}, { framework: 'astro' })[1].code?.framework).toBe('react')
  })

  it('refuses a layout without its code', () => {
    expect(() => generate({ 'layouts/order-list/screen.tsx': undefined })).toThrow(/order-list: its code is missing: .*screen\.tsx/)
    expect(() => generate({ 'layouts/order_list.dart': undefined }, { framework: 'flutter' })).toThrow(/order-list: its code is missing: .*order_list\.dart/)
  })

  it.each([
    ['a package an app may not have', edited('layouts/order-list/screen.tsx', "'react'", "'next/link'"), 'imports next/link'],
    ['a file beside it', edited('layouts/order-list/screen.tsx', "'use client'\n", "'use client'\nimport './order.css'\n"), 'imports ./order.css'],
    ['no default export', edited('layouts/order-list/screen.tsx', 'export default function', 'export function'), 'has no default export'],
    ['a mistake in it', edited('layouts/order-list/screen.tsx', '</Button>', '</Buton>'), 'screen.tsx cannot be read'],
  ])('refuses code with %s', (_, files, problem) => {
    expect(() => generate(files)).toThrow(problem)
  })

  it('takes the code a screen shows for text', () => {
    const shown = "\nconst SAMPLE = `\nimport { send } from './send.js'\nexport default send`\n"
    expect(() => generate(edited('layouts/order-list/screen.tsx', '\nexport default', `${shown}\nexport default`))).not.toThrow()
    expect(() => generate(edited('layouts/order-list/screen.tsx', '\nexport default', `${shown}\nexport`))).toThrow('has no default export')
  })

  it('refuses Dart code that is not the one widget', () => {
    const file = 'layouts/order_list.dart'
    expect(() => generate(edited(file, 'class OrderListLayout', 'class OrdersPage'), { framework: 'flutter' })).toThrow('has no class OrderListLayout')
    expect(() => generate(edited(file, 'package:flutter/widgets.dart', 'package:http/http.dart'), { framework: 'flutter' })).toThrow('imports package:http/http.dart')
  })

  it.each([
    ['a component that does not exist', edited(LAYOUT, 'data-table', 'data-tabel'), 'there is no component data-tabel.'],
    ['a guide that does not exist', edited(LAYOUT, 'related: [buttons]', 'related: [button-row]'), 'button-row in related is not another guide.'],
    ['itself as related', edited(LAYOUT, 'related: [buttons]', 'related: [order-list]'), 'order-list in related is not another guide.'],
    ['the id of another folder', edited(LAYOUT, 'id: order-list', 'id: orders'), 'its id is orders'],
    ['no summary', edited(LAYOUT, 'summary: ', 'summary:\nintro: '), 'summary has to be text.'],
    ['a field nobody reads', edited(LAYOUT, 'kind: layout', 'kind: layout\nsynonym: [orders]'), 'synonym is not a field of a guide.'],
    ['one word where a list belongs', edited(LAYOUT, 'related: [buttons]', 'related: buttons'), 'related has to be a list of texts.'],
    ['another kind', edited(LAYOUT, 'kind: layout', 'kind: pattern'), 'kind is pattern, and has to be layout or rule.'],
    ['fields that are not YAML', edited(LAYOUT, 'title: Order list', 'title: Order: list'), 'its fields are not valid YAML'],
    ['no fields', { [LAYOUT]: '# Order list\n' }, 'guide.md is missing, or does not start with its fields'],
    ['no guide.md', { [LAYOUT]: undefined, 'guides/order-list/notes.md': '' }, 'guide.md is missing'],
    ['a section left out', edited(LAYOUT, '## Small screens', '### Small screens'), 'a layout has the headings Use it when,'],
    ['an empty section', edited(RULE, '## Check\n\nText.', '## Check\n'), 'nothing is written under Check.'],
  ])('refuses a guide with %s', (_, files, problem) => {
    expect(() => generate(files)).toThrow(problem)
  })

  it('names every problem at once', () => {
    expect(() => generate({ ...edited(LAYOUT, 'data-table', 'grid'), ...edited(RULE, 'kind: rule', 'kind: layout') })).toThrow(/buttons: a layout has the headings[^]*buttons: its code is missing[^]*order-list: there is no component grid/)
  })

  it('takes a heading in a block of code for code', () => {
    expect(() => generate(edited(RULE, '## Examples\n\nText.', '## Examples\n\n```md\n## Orders\n```'))).not.toThrow()
  })

  it('does not ask a package without every component for them', () => {
    expect(() => generate({}, { framework: 'flutter', components: undefined })).not.toThrow()
  })
})

describe('searchGuides', () => {
  const ids = (query: string) => searchGuides(sampleGuides(), query).map(({ id }) => id)

  it.each([['order list'], ['orders'], ['index page'], ['Table View'], ['a screen to filter orders']])('finds a layout for "%s"', (query) => {
    expect(ids(query)[0]).toBe('order-list')
  })

  it('leaves out a guide that shares only a word with the search, or a word every guide has', () => {
    expect(ids('pick an order date')).toEqual([])
    expect(ids('page')).toEqual([])
    expect(ids('')).toEqual([])
  })
})

describe('refraction guide', () => {
  const catalog = () => sampleCatalog({ guides: sampleGuides() })
  const app = () => folder({ 'package.json': { name: 'app' } })
  const run = (args: string[], own = catalog()) => refraction(args, { cwd: app(), assetsDir: assets(own) })

  it('lists the layouts and the rules', async () => {
    const { out } = await run(['guide'])
    expect(out).toContain('@refraction-ui/react 2.0.0: 2 guides')
    expect(out).toMatch(/Layouts: .*\n {2}order-list {2}Orders to filter and open\.\n\nRules: .*\n {2}buttons {2}Where each button goes\./)
    expect((await run(['guide', '--json'])).json.guides).toEqual([
      { id: 'buttons', title: 'Buttons', kind: 'rule', summary: 'Where each button goes.' },
      { id: 'order-list', title: 'Order list', kind: 'layout', summary: 'Orders to filter and open.' },
    ])
  })

  it('prints a guide with the whole code of its screen', async () => {
    const { out } = await run(['guide', 'order-list'])
    expect(out).toContain('Order list (layout, @refraction-ui/react 2.0.0)')
    expect(out).toContain('Components: data-table, button.')
    expect(out).toContain('Other guides: buttons')
    expect(out).toContain('## Arrangement\n\nText.')
    expect(out).toMatch(/```tsx\n'use client'\n[^]*export default function Screen[^]*```$/)
    expect((await run(['guide', 'Order List', '--json'])).json.guide).toEqual(sampleGuides()[1])
  })

  it('leaves the code out when asked to', async () => {
    expect((await run(['guide', 'order-list', '--no-code'])).out).not.toContain('```')
    expect((await run(['guide', 'order-list', '--no-code', '--json'])).json.guide.code).toBeUndefined()
  })

  it('says that a layout has no Astro code, and which components Astro lacks', async () => {
    const astro = catalog()
    const own = { ...astro, package: '@refraction-ui/astro', framework: 'astro' as const, components: astro.components.filter(({ id }) => id !== 'data-table') }
    const { out } = await run(['guide', 'order-list'], own)
    expect(out).toContain('@refraction-ui/astro has no code for this layout. This is the screen in React')
    expect(out).toContain('Not in @refraction-ui/astro: data-table.')
    expect((await run(['guide', 'order-list', '--json'], own)).json.missing).toEqual(['data-table'])
  })

  it.each([
    ['table-view', 'Did you mean order-list?'],
    ['Buttosn', 'Did you mean buttons?'],
    ['checkbox', 'It is a component: `refraction show checkbox`.'],
    ['zeppelin', 'The guides are buttons, order-list.'],
  ])('helps with the name %s', async (name, hint) => {
    const { code, err } = await run(['guide', name])
    expect(code).toBe(2)
    expect(err).toContain(`There is no guide called ${name}.`)
    expect(err).toContain(hint)
  })

  it('has its own guides ready for a version that came without them', async () => {
    const cwd = folder({ 'package.json': { dependencies: { '@refraction-ui/react': '^1.0.0' } }, ...installed(sampleCatalog({ version: '1.5.0' })) })
    expect((await refraction(['guide', 'buttons'], { cwd, assetsDir: assets(catalog()) })).out).toContain('@refraction-ui/react 1.5.0 is installed here and came without guides. These are those of 2.0.0')
    expect((await refraction(['guide'], { cwd })).err).toContain('@refraction-ui/react 1.5.0 came without guides.')
  })

  it('is in the results of a search, apart from the components', async () => {
    const { code, out } = await run(['search', 'table view'])
    expect(code).toBe(0)
    expect(out).toMatch(/^data-table [^]*Guides\n {2}order-list {2}layout {2}Orders to filter and open\.\n\nRead one with `refraction guide order-list`\.$/)
    expect((await run(['search', 'table view', '--json'])).json).toMatchObject({ matches: [{ id: 'data-table' }], guides: [{ id: 'order-list', kind: 'layout' }] })
    // Nothing but a guide is an answer too.
    expect(await run(['search', '404'])).toMatchObject({ code: 0, out: expect.stringMatching(/^Guides\n {2}buttons {2}rule/) })
  })

  it('is where `show` sends somebody who asks it for a guide', async () => {
    expect((await run(['show', 'order-list'])).err).toContain('It is a guide: `refraction guide order-list`.')
  })
})
