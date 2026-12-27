import { spawnSync } from 'node:child_process'
import { cpSync, mkdirSync, mkdtempSync, realpathSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { afterEach } from 'vitest'
import { SKILL, TEMPLATE } from '../src/catalog/frameworks.js'
import type { Catalog, Guide } from '../src/catalog/types.js'
import { generateGuides } from '../src/generate/guides.js'
import type { Io } from '../src/io.js'
import { run } from '../src/program.js'

const made: string[] = []
afterEach(() => made.splice(0).forEach((dir) => rmSync(dir, { recursive: true, force: true })))

// A test here can run for seconds without a pause: it builds a TypeScript program, or a whole package. The
// worker answers the runner only between such stretches, and a reply that waits 60 seconds fails the run
// though every test passed. So each test ends by letting the waiting messages in.
afterEach(() => new Promise<void>((resolve) => setImmediate(resolve)))

/** A folder with these files in it, removed after the test. */
export function folder(files: Record<string, string | object> = {}): string {
  const dir = realpathSync(mkdtempSync(join(tmpdir(), 'refraction-test-')))
  made.push(dir)
  for (const [path, content] of Object.entries(files)) {
    mkdirSync(dirname(join(dir, path)), { recursive: true })
    writeFileSync(join(dir, path), typeof content === 'string' ? content : JSON.stringify(content))
  }
  return dir
}

export function git(dir: string, ...args: string[]): void {
  const identity = ['-c', 'user.name=Test', '-c', 'user.email=test@example.com', '-c', 'commit.gpgsign=false']
  const result = spawnSync('git', [...identity, ...args], { cwd: dir, encoding: 'utf8' })
  if (result.status !== 0) throw new Error(result.stderr)
}

const text = (name: string, required = false, extra = {}) => ({ name, type: 'string', required, ...extra })

/** A small library, so a test says what it depends on. */
export function sampleCatalog(changes: Partial<Catalog> = {}): Catalog {
  const react = '@refraction-ui/react'
  const part = (name: string, props: Catalog['components'][number]['parts'][number]['props'] = [], extra = {}) => ({ name, from: react, props, ...extra })
  const component = (id: string, category: string, summary: string, parts: ReturnType<typeof part>[], extra = {}) => ({ id, title: parts[0].name, category, summary, parts, types: [], usage: [], examples: [], ...extra })
  const components = [
    component('button', 'Inputs', 'A clickable button. It has variants.', [part('Button', [{ name: 'variant', type: '"default" | "outline"', required: false, default: "'default'", description: 'Visual style.' }, { name: 'loading', type: 'boolean', required: false }], { element: 'HTMLButtonElement', description: 'A button.' })], {
      docsUrl: 'https://example.com/components/button/',
      usage: ["import { Button } from '@refraction-ui/react'"],
      examples: [
        { id: 'variants', title: 'Variants', component: 'ButtonExamples', props: { section: 'variants' } },
        { id: 'sizes', title: 'Sizes', component: 'ButtonExamples', props: { section: 'sizes' } },
      ],
    }),
    component('checkbox', 'Inputs', 'A box to tick.', [part('Checkbox')]),
    component('data-table', 'Data Display', 'A table of rows.', [part('DataTable', [{ name: 'columns', type: 'Column[]', required: true }])], {
      types: [{ name: 'Column', members: [text('id', true)] }, { name: 'Align', definition: "'start' | 'end' | string" }],
    }),
    component('dialog', 'Overlays', 'A modal window.', [part('Dialog'), part('DialogTitle')]),
    component('input', 'Inputs', 'A line of text.', [part('Input', [text('label')])]),
    component('sheet', 'Overlays', 'A panel from an edge.', [part('Sheet')]),
  ]
  return {
    schema: 1,
    package: react,
    version: '2.0.0',
    framework: 'react',
    components,
    exports: { ...Object.fromEntries(components.flatMap(({ parts }) => parts.map(({ name }) => [name, [react]]))), cn: [react], ThemeProvider: [`${react}/theme`] },
    typeExports: { ButtonProps: [react] },
    tokens: [
      { name: '--primary', light: '250 50% 50%', dark: '250 50% 65%', color: 'primary' },
      { name: '--primary-foreground', light: '0 0% 100%', color: 'primary-foreground' },
      { name: '--border', light: '240 6% 92%', dark: '240 5% 14%', color: 'border' },
      { name: '--ring', light: '250 50% 50%', color: 'ring' },
      { name: '--radius', light: '0.375rem' },
    ],
    ...changes,
  }
}

const section = (heading: string) => `## ${heading}\n\nText.`
const guideFile = (fields: string[], headings: string[]) => ['---', ...fields, '---', '', headings.map(section).join('\n\n'), ''].join('\n')

/** Two guides as their authors leave them: a layout with its code in both languages, and a rule. */
export function guideFiles(): Record<string, string> {
  return {
    'guides/order-list/guide.md': guideFile(
      ['id: order-list', 'title: Order list', 'kind: layout', 'summary: Orders to filter and open.', 'synonyms: [table view, index page]', 'components: [data-table, button]', 'related: [buttons]'],
      ['Use it when', 'Use something else when', 'Arrangement', 'Actions', 'States', 'Small screens', 'Mistakes'],
    ),
    'guides/buttons/guide.md': guideFile(
      ['id: buttons', 'title: Buttons', 'kind: rule', 'summary: Where each button goes.', 'synonyms: [call to action, 404]', 'components: [button]', 'related: [order-list]'],
      ['The rule', 'How to decide', 'Examples', 'Check'],
    ),
    'layouts/order-list/screen.tsx': `'use client'\n\nimport { useState } from 'react'\nimport {\n  Button,\n  DataTable,\n} from '@refraction-ui/react'\n\nexport default function Screen() {\n  const [open, setOpen] = useState(false)\n  return <Button onClick={() => setOpen(!open)}>Open</Button>\n}\n`,
    'layouts/order_list.dart': `import 'package:flutter/widgets.dart';\nimport 'package:refraction_ui/refraction_ui.dart';\n\nclass OrderListLayout extends StatelessWidget {}\n`,
  }
}

/** The same two as a catalogue has them. */
export function sampleGuides(): Guide[] {
  const dir = folder(guideFiles())
  return generateGuides({ guidesDir: join(dir, 'guides'), layoutsDir: join(dir, 'layouts'), framework: 'react' })
}

const packageDir = join(import.meta.dirname, '..')

/** What the published package has next to the CLI. */
export function assets(catalog: Catalog | undefined = sampleCatalog()): string {
  const dir = folder(catalog ? { 'catalog.json': catalog } : {})
  // As the build does it: a package has the skill and the template of its own framework.
  const framework = catalog?.framework ?? 'react'
  for (const [name, own] of [['skills', SKILL[framework]], ['templates', TEMPLATE[framework]]]) cpSync(join(packageDir, name, own), join(dir, name, own), { recursive: true })
  return dir
}

/** The library as an app has it in node_modules. */
export function installed(catalog: Catalog | string, name = '@refraction-ui/react'): Record<string, string | object> {
  const version = typeof catalog === 'string' ? catalog : catalog.version
  return {
    [`node_modules/${name}/package.json`]: { name, version, peerDependencies: { react: '>=18' } },
    ...(typeof catalog === 'string' ? {} : { [`node_modules/${name}/cli/catalog.json`]: catalog }),
  }
}

/**
 * The library as versions from before the catalogue have it: types alone. It exports Button,
 * Input and Old, Dialog under the name Modal, and ThemeProvider from `/theme`.
 */
export function installedTypes(version: string, name = '@refraction-ui/react'): Record<string, string | object> {
  const dir = `node_modules/${name}`
  return {
    [`${dir}/package.json`]: {
      name,
      version,
      peerDependencies: { react: '>=18' },
      exports: { '.': { types: './dist/index.d.ts', import: './dist/index.js' }, './theme': './dist/theme.d.ts', './styles.css': './dist/styles.css', './gone': './dist/gone.d.ts' },
    },
    [`${dir}/dist/index.d.ts`]: [
      `export * from './internal/react-button/index.js'`,
      `export { Dialog as Modal, type DialogProps } from './internal/react-dialog/index.js'`,
      `export type { Tone } from './internal/react-dialog/index.js'`,
      `export * from 'another-package'`,
      `import { helper, Input } from './internal/shared.js'`,
      `import type { Shape } from './internal/shared.js'`,
      `import theme from './theme.js'`,
      `declare function Old(): null`,
      `interface Local {}`,
      `export { helper, Input, Shape, Old, Local, theme }`,
      `export declare const cn: () => string, cva: () => string`,
      `export * from './internal/loop-a.js'`,
    ].join('\n'),
    [`${dir}/dist/internal/react-button/index.d.ts`]: 'export declare function Button(): null\nexport interface ButtonProps {}\nexport default Button',
    [`${dir}/dist/internal/react-dialog/index.d.ts`]: `export declare function Dialog(): null\nexport interface DialogProps {}\nexport type Tone = 'a'`,
    [`${dir}/dist/internal/shared.d.ts`]: 'export declare function helper(): void\nexport declare class Input {}\nexport interface Shape {}',
    [`${dir}/dist/internal/loop-a.d.ts`]: `export * from './loop-b.js'\nexport declare const A: 1`,
    [`${dir}/dist/internal/loop-b.d.ts`]: `export * from './loop-a.js'\nexport declare const B: 2`,
    [`${dir}/dist/theme.d.ts`]: 'declare function ThemeProvider(): null\nexport { ThemeProvider }\nexport default ThemeProvider',
    [`${dir}/dist/styles.css`]: ':root { --primary: 9 9% 9%; --old: 1px; }',
  }
}

export interface Ran {
  code: number
  out: string
  err: string
  json: any // eslint-disable-line @typescript-eslint/no-explicit-any
}

export interface RunOptions {
  cwd: string
  assetsDir?: string
  io?: Partial<Io>
}

export const noNetwork = (() => Promise.reject(new Error('there is no network in this test'))) as typeof fetch

export async function refraction(args: string[], { cwd, assetsDir = assets(), io = {} }: RunOptions): Promise<Ran> {
  const out: string[] = []
  const err: string[] = []
  const code = await run(args, { cwd, env: { PATH: process.env.PATH, HOME: cwd }, nodeVersion: '22.0.0', platform: process.platform, out: (line) => out.push(line), err: (line) => err.push(line), fetch: noNetwork, ...io }, assetsDir)
  const printed = out.join('\n')
  return { code, out: printed, err: err.join('\n'), json: args.includes('--json') && printed ? JSON.parse(printed) : undefined }
}

/** A tar file as npm and pub write one. */
export function tar(files: Record<string, string>, { longNames = false } = {}): Buffer {
  const entry = (name: string, body: string, type: string) => {
    const header = Buffer.alloc(512)
    header.write(name, 0)
    header.write(`${Buffer.byteLength(body).toString(8).padStart(11, '0')}\0`, 124)
    header.write(type, 156)
    const padded = Buffer.alloc(Math.ceil(Buffer.byteLength(body) / 512) * 512)
    padded.write(body)
    return [header, padded]
  }
  const blocks = Object.entries(files).flatMap(([name, body]) => (longNames ? [...entry('PaxHeader', `${name.length + 9} path=${name}\n`, 'x'), ...entry('short', body, '0')] : entry(name, body, '0')))
  return Buffer.concat([...blocks, Buffer.alloc(1024)])
}
