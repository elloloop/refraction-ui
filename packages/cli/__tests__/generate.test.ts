import { describe, expect, it } from 'vitest'
import { generateCatalog, type GenerateOptions } from '../src/generate/index.js'
import { readDocsPage } from '../src/generate/docs-page.js'
import { readTokens } from '../src/generate/tokens.js'
import { astroModule } from '../src/generate/program.js'
import { folder } from './support.js'

const REACT_TYPES = `
export type ReactNode = string | null
export interface ReactElement { type: string }
export interface MouseEventHandler<T> { (event: T): void }
`

const PAGE = `
import { WidgetExamples } from './examples'
const shared = { name: 'tone', default: "'calm'" }
const widgetProps = [
  shared,
  { name: 'rows', type: 'Row[]', description: 'What to ' + 'show.' },
  { name: 'WidgetTitle', description: 'The heading.' },
]
const usage = \`<Widget rows={[]} />\`
export default function Page() {
  return (
    <div>
      <h1>Widget</h1>
      <p>Shows <code>rows</code> of things{' '}
        in order &amp; nothing else.</p>
      <h2>Basic use</h2>
      <p>The plain one.</p>
      <WidgetExamples section="basic" />
      <h2>Twice</h2>
      <WidgetExamples section="basic" wide />
      <CodeBlock frameworks={{ react: usage, astro: '<!-- Astro implementation pending -->' }} />
      <h2>Widget Props</h2>
      <PropsTable props={widgetProps} />
    </div>
  )
}`

function library(): GenerateOptions {
  const dir = folder({
    'react.d.ts': REACT_TYPES,
    'dist/index.d.ts': `export * from './internal/react-widget/index.js'\nexport { Gauge } from './internal/react-gauge/index.js'`,
    'dist/form.d.ts': `export { Widget } from './internal/react-widget/index.js'\nexport declare function useForm(): void`,
    'dist/internal/react-widget/index.js': `
      /* an old note: var(--gone) */
      // and var(--gone-too)
      const tokens = { ring: { variable: '--rfr-ring', fallback: 'hsl(var(--ring))' }, edge: { fallback: "hsl(var(--edge))" } }
      const style = { color: 'hsl(var(--primary) / 0.5)', width: 'var(--gap, 4px)', height: 'var(--row)', '--row': '2rem', inset: 'var(--tw-ring-inset)', fill: 'hsl(var(--rfr-leaf))', margin: 'var(--page-gap)' }`,
    'dist/internal/react-widget/widget.test.js': `const style = 'var(--only-in-a-test)'`,
    'dist/internal/react-widget/__tests__/a.js': `const style = 'var(--only-in-a-test)'`,
    'dist/internal/react-widget/index.d.ts.map': 'var(--not-code)',
    'dist/internal/react-widget/index.d.ts': `
      import type { ReactElement, ReactNode, MouseEventHandler } from '../../../react.js'
      export type Tone = 'calm' | 'loud'
      export type Anything = Tone | number[]
      export type Reason = 'key' | 'pointer'
      export interface Outcome { kept: boolean }
      export interface Row { id: string; children?: Row[]; onPick?(row: Row, meta: { reason: Reason }): Outcome }
      interface DivAttributes { onClickCapture?: MouseEventHandler<HTMLDivElement> }
      export interface WidgetProps extends DivAttributes {
        /** @default 'calm' */
        tone?: Tone
        rows: Row[]
        pick?: ((row: Row, index: number) => void) | undefined
        both?: Anything
        label?: ReactNode
        /**
         * Text above the rows.
         * @deprecated Use label.
         */
        heading?: string
      }
      /**
       * Widget — shows rows.
       *
       * Built on the headless core.
       */
      export declare function Widget(props: WidgetProps): ReactElement
      export declare function WidgetTitle(): null
      export declare class Boundary { constructor(props: { fallback: string }); props: { fallback: string }; render(): ReactNode }
      export declare class Registry { add(): void }
      export declare const widgetVariants: () => string
      export declare function Format(value: string): string`,
    'dist/internal/react-gauge/index.d.ts': `
      import type { ReactElement } from '../../../react.js'
      /** A dial. */
      export declare function Gauge(props: { value: number }): ReactElement`,
    'docs/widget/page.tsx': PAGE,
    'docs/widget/Widget.stories.tsx': `const meta = { title: 'Data Display/Widget' }`,
    'docs/widget/examples.tsx': '',
    'theme.css': ':root { --primary: 1 2% 3%; } .dark { --primary: 4 5% 6%; }',
  })
  return {
    framework: 'react',
    package: '@refraction-ui/react',
    version: '1.2.3',
    entries: { '@refraction-ui/react': `${dir}/dist/index.d.ts`, '@refraction-ui/react/form': `${dir}/dist/form.d.ts` },
    docsDir: `${dir}/docs`,
    docsUrl: 'https://example.com',
    stylesheet: `${dir}/theme.css`,
    colors: { primary: { DEFAULT: 'hsl(var(--primary))' } },
    // As the build names them: the component's own folder, and one that this library does not have.
    codeOf: (origin) => [`${dir}/dist/internal/${origin}`, `${dir}/dist/internal/${origin}-core`],
  }
}

describe('generateCatalog', () => {
  const catalog = () => generateCatalog(library())
  const widget = () => catalog().components.find((component) => component.id === 'widget')!
  const props = () => Object.fromEntries(widget().parts[0].props.map((prop) => [prop.name, prop]))

  it('lists the components and leaves out functions and classes that are not one', () => {
    expect(catalog().components.map(({ id, parts }) => [id, parts.map((part) => part.name)])).toEqual([
      ['gauge', ['Gauge']],
      ['widget', ['Widget', 'WidgetTitle', 'Boundary']],
    ])
  })

  it('records every export and where it comes from', () => {
    const { exports, typeExports } = catalog()
    expect(exports.Widget).toEqual(['@refraction-ui/react', '@refraction-ui/react/form'])
    expect(exports.useForm).toEqual(['@refraction-ui/react/form'])
    expect(exports.Registry).toEqual(['@refraction-ui/react'])
    expect(typeExports.Row).toEqual(['@refraction-ui/react'])
  })

  it('prints the values a prop allows, and drops the undefined an optional one adds', () => {
    expect(props().tone.type).toBe('"calm" | "loud"')
    expect(props().pick.type).toBe('(row: Row, index: number) => void')
  })

  it('puts required props first', () => {
    expect(widget().parts[0].props[0]).toMatchObject({ name: 'rows', required: true })
  })

  it('names the element whose attributes a part takes, without listing them', () => {
    expect(widget().parts[0].element).toBe('HTMLDivElement')
    expect(props().onClickCapture).toBeDefined()
  })

  it('takes defaults from the types first and then from the docs page', () => {
    expect(props().tone.default).toBe("'calm'")
    expect(props().rows.description).toBe('What to show.')
    expect(widget().parts[1].description).toBe('The heading.')
  })

  it('includes the shape of each type a prop leads to, once, even when it contains itself', () => {
    expect(widget().types).toEqual([
      { name: 'Anything', definition: 'Tone | number[]' },
      { name: 'Outcome', members: [{ name: 'kept', type: 'boolean', required: true }] },
      { name: 'Reason', definition: "'key' | 'pointer'" },
      { name: 'Row', members: [expect.objectContaining({ name: 'id' }), expect.objectContaining({ name: 'children' }), expect.objectContaining({ name: 'onPick' })] },
      { name: 'Tone', definition: "'calm' | 'loud'" },
    ])
  })

  it('says what a component is without repeating its name', () => {
    expect(widget().parts[0].description).toBe('Shows rows.')
  })

  it('reads the title, category, summary, usage and examples from the docs', () => {
    expect(widget()).toMatchObject({
      title: 'Widget',
      category: 'Data Display',
      summary: 'Shows rows of things in order & nothing else.',
      docsUrl: 'https://example.com/components/widget/',
      usage: ['<Widget rows={[]} />'],
      examples: [
        { id: 'basic', title: 'Basic use', description: 'The plain one.', component: 'WidgetExamples', props: { section: 'basic' } },
        { id: 'basic-2', title: 'Twice', props: { section: 'basic', wide: true } },
      ],
    })
  })

  it('describes a component that has no docs page from its types', () => {
    expect(catalog().components[0]).toMatchObject({ title: 'Gauge', category: 'Other', summary: 'A dial.', examples: [] })
  })

  it('reads the tokens of the default theme', () => {
    expect(catalog().tokens).toEqual([{ name: '--primary', light: '1 2% 3%', dark: '4 5% 6%', color: 'primary' }])
  })

  it('lists the tokens that the code of a component reads with nothing to fall back on', () => {
    // Not what a comment or a token contract names, what has a fallback, or what it sets itself.
    expect(widget().reads).toEqual(['hsl(var(--primary))', 'hsl(var(--rfr-leaf))', 'var(--page-gap)'])
    expect(catalog().components[0]).not.toHaveProperty('reads')
  })

  it('lists the custom properties that style a component', () => {
    expect(widget().settings).toEqual(['--rfr-ring'])
    expect(catalog().components[0]).not.toHaveProperty('settings')
  })

  it('says what is deprecated, and what to use instead', () => {
    expect(props().heading.description).toBe('Deprecated: Use label. Text above the rows.')
  })

  it('does not list what another library exports as a component of this one', () => {
    const dir = folder({
      'node_modules/form-lib/package.json': { name: 'form-lib', types: 'index.d.ts' },
      'node_modules/form-lib/index.d.ts': 'export declare function Controller(): null',
      'dist/index.d.ts': `export { Controller } from 'form-lib'`,
      'theme.css': '',
    })
    const made = generateCatalog({ ...library(), entries: { '@refraction-ui/react': `${dir}/dist/index.d.ts` }, stylesheet: `${dir}/theme.css`, codeOf: () => [] })
    expect(made).toMatchObject({ components: [], exports: { Controller: ['@refraction-ui/react'] } })
  })

  it('reads the props of an Astro component from its frontmatter', () => {
    const dir = folder({
      'dist/index.ts': `export * from './astro-badge/index.ts'\nexport * from './astro-empty/index.ts'`,
      'dist/astro-badge/index.ts': `export { default as Badge } from './Badge.astro'`,
      'dist/astro-badge/Badge.astro': `---\ninterface Props { tone?: 'calm' | 'loud' }\nconst { tone } = Astro.props\n---\n<span>{tone}</span>`,
      'dist/astro-empty/index.ts': 'export {}',
      'dist/astro-empty/Empty.astro': '<div />',
      'theme.css': '',
    })
    const catalog = generateCatalog({ ...library(), framework: 'astro', package: '@refraction-ui/astro', entries: { '@refraction-ui/astro': `${dir}/dist/index.ts` }, stylesheet: `${dir}/theme.css`, codeOf: (origin) => [`${dir}/dist/${origin}`] })
    // Empty.astro ships in the package, but nobody can import it, so it is not listed.
    expect(catalog.components).toMatchObject([{ id: 'badge', parts: [{ name: 'Badge', props: [{ name: 'tone', type: '"calm" | "loud"', required: false }] }], examples: [] }])
  })

  it('refuses an entry that exports nothing at all', () => {
    const dir = folder({ 'dist/index.d.ts': 'declare const x: number' })
    expect(() => generateCatalog({ ...library(), entries: { x: `${dir}/dist/index.d.ts` } })).toThrow('is not a module')
  })
})

describe('readDocsPage', () => {
  it('leaves out code an adapter does not have yet', () => {
    expect(readDocsPage(PAGE, 'astro').usage).toEqual([])
  })

  it('skips a table whose rows are computed', () => {
    expect(readDocsPage('const a = () => <PropsTable props={rows.map(String)} />', 'react').tables).toEqual([])
  })

  it('reads spreads, template strings and plain code blocks', () => {
    const page = readDocsPage("const more = [{ name: 'b' }]\nconst n = 2\nconst rows = [{ name: `a${n}`, ok: true, no: false, nil: null }, ...more]\nconst a = () => <><PropsTable props={rows} /><CodeBlock code=\"x()\" /></>", 'react')
    expect(page.tables[0].rows).toEqual([{ name: 'a2', ok: true, no: false, nil: null }, { name: 'b' }])
    expect(page.usage).toEqual(['x()'])
  })
})

describe('readTokens', () => {
  it('keeps a dark value only where it differs', () => {
    const css = '/* :root { --no: 1; } */ :root { --a: 1; --b:  2\n 3; } .dark,[data-theme="dark"] { --a: 1; --b: 4; --c: 5; } .x { --d: 6; }'
    expect(readTokens(css, {})).toEqual([{ name: '--a', light: '1' }, { name: '--b', light: '2 3', dark: '4' }, { name: '--c', light: '', dark: '5' }])
  })

  it('names a nested colour after its path', () => {
    expect(readTokens(':root { --x: 1 2% 3%; }', { sidebar: { accent: 'hsl(var(--x))', none: 'red' } })[0].color).toBe('sidebar-accent')
  })
})

describe('astroModule', () => {
  it('gives a component without props an empty props type', () => {
    expect(astroModule('<hr />')).toContain('(props: {})')
  })
})

describe('the default of a preset', () => {
  it('is what its own code gives, not what the component it wraps documents', () => {
    const dir = folder({
      'react.d.ts': REACT_TYPES,
      'dist/index.d.ts': `export * from './internal/react-card/index.js'`,
      'dist/internal/react-card/index.d.ts': `
        import type { ReactElement } from '../../../react.js'
        export interface CardProps { bordered?: boolean }
        export declare function Card(props: CardProps): ReactElement
        export declare function FramedCard(props: CardProps): ReactElement`,
      'src/card.tsx': `
        export function Card({ bordered = false }) { return null }
        export const FramedCard = forwardRef(function FramedCard({ bordered = true, ...props }, ref) { return null })`,
      'docs/card/page.tsx': `
        const rows = [{ name: 'bordered', default: 'false' }]
        export default function Page() { return <div><h1>Card</h1><h2>Props</h2><PropsTable props={rows} /></div> }`,
    })
    const [card] = generateCatalog({
      ...library(),
      entries: { '@acme/react': `${dir}/dist/index.d.ts` },
      docsDir: `${dir}/docs`,
      codeOf: () => [`${dir}/src`],
    }).components
    const bordered = (name: string) => card.parts.find((part) => part.name === name)?.props.find((prop) => prop.name === 'bordered')?.default
    expect(bordered('Card')).toBe('false')
    expect(bordered('FramedCard')).toBe('true')
  })
})
