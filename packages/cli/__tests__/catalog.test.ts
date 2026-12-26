import { describe, expect, it } from 'vitest'
import { compareParts, newComponents } from '../src/catalog/compare.js'
import { findComponent, searchCatalog } from '../src/catalog/search.js'
import type { Catalog, Prop } from '../src/catalog/types.js'
import { catalogFromTypes } from '../src/catalog/installed.js'
import { findInstalled } from '../src/project/packages.js'
import { assets, folder, installed, installedTypes, refraction, sampleCatalog } from './support.js'

const ids = (query: string) => searchCatalog(sampleCatalog(), query).map((match) => match.component.id)

describe('searchCatalog', () => {
  it('finds a component by the name other libraries give it', () => {
    expect(ids('modal')[0]).toBe('dialog')
    expect(ids('drawer')[0]).toBe('sheet')
  })

  it('puts the component itself before others that mention the word', () => {
    expect(ids('button')[0]).toBe('button')
    expect(ids('data table')[0]).toBe('data-table')
  })

  it('finds one by a prop and by what it is for', () => {
    expect(ids('columns')).toEqual(['data-table'])
    expect(ids('a box to tick')[0]).toBe('checkbox')
  })

  it('finds nothing for words that say nothing', () => {
    expect(ids('the of a')).toEqual([])
    expect(ids('')).toEqual([])
  })
})

describe('findComponent', () => {
  it.each(['data-table', 'DataTable', 'datatable', 'Data Table'])('accepts %s', (name) => {
    expect(findComponent(sampleCatalog(), name)?.id).toBe('data-table')
  })

  it('finds the component a part belongs to', () => {
    expect(findComponent(sampleCatalog(), 'DialogTitle')?.id).toBe('dialog')
  })
})

describe('compareParts', () => {
  const withProps = (props: Prop[]): Catalog => {
    const catalog = sampleCatalog()
    catalog.components[0].parts[0].props = props
    return catalog
  }
  const prop = (name: string, type: string, required = false): Prop => ({ name, type, required })
  const compare = (before: Prop[], after: Prop[]) => compareParts(withProps(before), withProps(after), ['Button'])

  it('reports what stops working', () => {
    const before = [prop('gone', 'string'), prop('tone', '"a" | "b"'), prop('label', 'string')]
    const after = [prop('tone', '"a"'), prop('label', 'string', true), prop('id', 'string', true)]
    expect(compare(before, after)).toEqual([
      { name: 'Button', breaking: ['gone was removed', 'tone was "a" | "b" and is now "a"', 'label is now required', 'id is new and required'], added: ['id'] },
    ])
  })

  it('does not call another allowed value a break', () => {
    expect(compare([prop('tone', '"a" | "b"')], [prop('tone', '"a" | "b" | "c"')])).toEqual([])
  })

  it('reports an export that is gone, and ignores one that was never there', () => {
    const to = sampleCatalog()
    delete to.exports.Input
    expect(compareParts(sampleCatalog(), to, ['Input', 'Mine'])).toEqual([{ name: 'Input', breaking: ['is no longer exported'], added: [] }])
  })

  it('lists the components that are new', () => {
    const from = sampleCatalog()
    from.components = from.components.filter((component) => component.id !== 'sheet')
    expect(newComponents(from, sampleCatalog())).toEqual(['sheet'])
  })
})

describe('refraction list, search, show and tokens', () => {
  const run = (...args: string[]) => refraction(args, { cwd: folder({ 'package.json': { name: 'app' } }) })

  it('lists names by category, and what each is for only when asked for one', async () => {
    const all = await run('list')
    expect(all.out).toContain('@refraction-ui/react 2.0.0: 6 components')
    expect(all.out).toContain('Inputs\n  button, checkbox, input')
    expect(all.out).not.toContain('A clickable button.')
    const inputs = await run('list', '--category', 'inputs')
    expect(inputs.out).toContain('button    A clickable button.')
    expect(inputs.out).not.toContain('dialog')
  })

  it('names the categories when one does not exist', async () => {
    const { code, err } = await run('list', '--category', 'Nope')
    expect(code).toBe(2)
    expect(err).toContain('The categories are Data Display, Inputs, Overlays.')
  })

  it('stops at the limit', async () => {
    const { json } = await run('search', 'a', 'modal', 'button', '--limit', '1', '--json')
    expect(json.matches).toHaveLength(1)
  })

  it('exits with 1 when nothing matches', async () => {
    const { code, out } = await run('search', 'zeppelin')
    expect(code).toBe(1)
    expect(out).toContain('Nothing matches "zeppelin"')
  })

  it('shows all that is needed to use a component', async () => {
    const { out } = await run('show', 'button')
    expect(out).toContain("import { Button } from '@refraction-ui/react'")
    expect(out).toContain(`variant?: "default" | "outline" = 'default'\n      Visual style.`)
    expect(out).toContain('Also takes every HTMLButtonElement attribute.')
    expect(out).toContain('variants  Variants')
    expect(out).toContain('https://example.com/components/button/')
  })

  it('says what a component is called in Flutter, or why it is not there', async () => {
    const catalog = sampleCatalog()
    const [button] = catalog.components
    button.settings = ['--rfr-button-bg', '--rfr-button-fg']
    catalog.components.push({ ...button, id: 'slot', parts: [{ name: 'Slot', from: catalog.package, props: [] }], settings: undefined })
    const show = (...args: string[]) => refraction(['show', ...args], { cwd: folder(), assetsDir: assets(catalog) })
    expect((await show('button')).out).toContain('In Flutter: RefractionButton\n')
    expect((await show('button')).out).toContain('Style it with 2 custom properties, such as --rfr-button-bg. `refraction show button --json` lists them.')
    expect((await show('slot')).out).toMatch(/\nNot in Flutter: .+\./)
    const { json } = await show('button', 'slot', '--json')
    expect(json.components[0]).toMatchObject({ counterpart: { framework: 'flutter', name: 'RefractionButton' }, settings: button.settings })
    expect(json.components[1].counterpart).toEqual({ framework: 'flutter', reason: expect.any(String) })
  })

  it('says nothing about Flutter for Astro, which is not compared with it', async () => {
    const { out } = await refraction(['show', 'button'], { cwd: folder(), assetsDir: assets(sampleCatalog({ framework: 'astro' })) })
    expect(out).toContain('Button')
    expect(out).not.toContain('Flutter')
  })

  it('shows the types a prop needs', async () => {
    const { out } = await run('show', 'DataTable')
    expect(out).toContain('columns: Column[]')
    expect(out).toContain('type Column\n  id: string')
    expect(out).toContain("type Align = 'start' | 'end' | string")
  })

  it('suggests a component for a name that does not exist', async () => {
    const { code, err } = await run('show', 'modal')
    expect(code).toBe(2)
    expect(err).toContain('Did you mean dialog, sheet?')
    expect((await run('show', 'zeppelin')).err).toContain('List every component')
  })

  it('names the tokens, and shows values for the ones asked for', async () => {
    const all = await run('tokens')
    expect(all.out).toContain('Colours\n  primary, primary-foreground, border, ring')
    expect(all.out).toContain('Others\n  --radius')
    expect(all.out).not.toContain('250 50% 50%')
    const { out } = await run('tokens', 'r')
    expect(out).toMatch(/--primary +250 50% 50% +250 50% 65% +bg-primary/)
    expect(out).toMatch(/--primary-foreground +0 0% 100% +\(same\) +text-primary-foreground/)
    expect(out).toMatch(/--border .* border-border/)
    expect(out).toMatch(/--ring .* ring-ring/)
    expect(out).toMatch(/--radius .* var\(--radius\)/)
    expect((await run('tokens', 'nope')).code).toBe(2)
  })
})

describe('which catalogue is used', () => {
  const app = { 'package.json': { dependencies: { '@refraction-ui/react': '^1.0.0' } } }

  it('is the installed version, not the one the CLI came with', async () => {
    const theirs = sampleCatalog({ version: '1.5.0' })
    const { json } = await refraction(['list', '--json'], { cwd: folder({ ...app, ...installed(theirs) }) })
    expect(json).toMatchObject({ version: '1.5.0' })
    expect(json.note).toBeUndefined()
  })

  it('is its own when the installed version has none, and it says so', async () => {
    const cwd = folder({ ...app, ...installed('0.9.0') })
    for (const command of [['list'], ['search', 'button'], ['show', 'button'], ['tokens']]) {
      expect((await refraction(command, { cwd })).out).toContain('note: @refraction-ui/react 0.9.0 is installed here and has no catalogue')
    }
  })

  it('takes the names from the types of a version that came without one', async () => {
    const cwd = folder({ ...app, ...installedTypes('0.9.0'), 'a.tsx': `import { Button, Dialog, ThemeProvider, Modal, Old } from '@refraction-ui/react'` })
    const listed = await refraction(['list', '--json'], { cwd })
    expect(listed.json).toMatchObject({ version: '0.9.0', note: '@refraction-ui/react 0.9.0 came without a catalogue. Names are read from its types; props are those of 2.0.0.' })
    // Dialog and Sheet are in 2.0.0, and 0.9.0 does not export them.
    expect(listed.json.components.map((component: { id: string }) => component.id)).toEqual(['button', 'input'])
    expect((await refraction(['tokens', '--json'], { cwd })).json.tokens).toEqual([{ name: '--primary', light: '9 9% 9%', color: 'primary' }, { name: '--old', light: '1px' }])
    const checked = await refraction(['check'], { cwd })
    expect(checked.out).not.toContain('note:')
    expect(checked.out).toContain(`'@refraction-ui/react' 0.9.0 does not export Dialog.`)
    expect(checked.out).toContain(`does not export ThemeProvider. Import it from '@refraction-ui/react/theme'.`)
    expect(checked.out).toContain('1 file checked, 2 findings:')
  })

  it('reads every way a module has of exporting a name', () => {
    const installed = findInstalled(folder({ ...app, ...installedTypes('0.9.0') }), '@refraction-ui/react')!
    const catalog = catalogFromTypes(installed, sampleCatalog())!
    const react = '@refraction-ui/react'
    expect(catalog.exports).toEqual({ Button: [react], Modal: [react], helper: [react], Input: [react], Old: [react], theme: [react], cn: [react], cva: [react], A: [react], B: [react], ThemeProvider: [`${react}/theme`] })
    expect(catalog.typeExports).toEqual({ ButtonProps: [react], DialogProps: [react], Tone: [react], Shape: [react], Local: [react] })
    expect(catalogFromTypes(installed, sampleCatalog())).toBe(catalog)
  })

  it('reads an Astro package, whose entry is its source', () => {
    const astro = '@refraction-ui/astro'
    const dir = folder({
      [`node_modules/${astro}/package.json`]: { name: astro, version: '0.9.0', exports: { '.': './dist/index.ts' } },
      [`node_modules/${astro}/dist/index.ts`]: `export { default as Button } from './Button.astro'\nexport { tone, type Tone } from './tone.ts'`,
      [`node_modules/${astro}/dist/Button.astro`]: '<button />',
      [`node_modules/${astro}/dist/tone.ts`]: `export const tone = 'calm'\nexport type Tone = string`,
    })
    const catalog = catalogFromTypes(findInstalled(dir, astro)!, sampleCatalog({ package: astro }))!
    expect(catalog).toMatchObject({ exports: { Button: [astro], tone: [astro] }, typeExports: { Tone: [astro] }, tokens: sampleCatalog().tokens })
    expect(catalog.components).toMatchObject([{ id: 'button', parts: [{ name: 'Button', from: astro }] }])
  })

  it('has nothing to read in a package without types', () => {
    const only = (manifest: object) => findInstalled(folder({ 'node_modules/x/package.json': { name: 'x', version: '1.0.0', ...manifest }, 'node_modules/x/main.d.ts': 'export declare const a: 1' }), 'x')!
    expect(catalogFromTypes(only({}), sampleCatalog())).toBeUndefined()
    expect(catalogFromTypes(only({ exports: { '.': { import: './main.js' }, './styles.css': './styles.css' } }), sampleCatalog())).toBeUndefined()
    expect(catalogFromTypes(only({ types: 'main.d.ts' }), sampleCatalog())!.exports).toEqual({ a: ['x'] })
  })

  it('ignores one written for another version of the format', async () => {
    const cwd = folder({ ...app, ...installed({ ...sampleCatalog({ version: '3.0.0' }), schema: 99 } as unknown as Catalog) })
    expect((await refraction(['list'], { cwd })).out).toContain('note:')
  })

  it('cannot be nothing', async () => {
    const empty = folder({ 'skills/x': '' })
    const { code, err } = await refraction(['list'], { cwd: folder(), assetsDir: empty })
    expect(code).toBe(2)
    expect(err).toContain('Install the package again.')
    expect((await refraction(['--version'], { cwd: folder(), assetsDir: empty })).out).toBe('unknown')
  })
})
