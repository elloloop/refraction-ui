import { writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { checkFile } from '../src/check/rules.js'
import { scanFile } from '../src/source/scan.js'
import { folder, git, installed, refraction, sampleCatalog } from './support.js'

const find = (source: string, file = 'a.tsx') => checkFile(scanFile(file, source), sampleCatalog())
const rules = (source: string, file?: string) => find(source, file).map((finding) => finding.rule)
const messages = (source: string, file?: string) => find(source, file).map((finding) => finding.message)

describe('imports', () => {
  it('accepts what the package exports, from where it exports it', () => {
    expect(rules(`import { Button, cn, type ButtonProps } from '@refraction-ui/react'\nimport { ThemeProvider } from '@refraction-ui/react/theme'\nimport * as R from '@refraction-ui/react'\nimport '@refraction-ui/react/styles.css'`)).toEqual([])
  })

  it('says where a name is when it is somewhere else', () => {
    expect(messages(`import { ThemeProvider } from '@refraction-ui/react'`)).toEqual(["'@refraction-ui/react' 2.0.0 does not export ThemeProvider. Import it from '@refraction-ui/react/theme'."])
  })

  it('recognises a slip of the finger, and does not guess further than that', () => {
    expect(messages(`import { Buton } from '@refraction-ui/react'`)[0]).toContain('Did you mean Button?')
    expect(messages(`import { Zeppelin } from '@refraction-ui/react'`)[0]).toContain('refraction search')
  })

  it('knows which packages are not published', () => {
    expect(messages(`import { Button } from '@refraction-ui/react-button'`)).toEqual(["'@refraction-ui/react-button' is not published to npm. Import Button from '@refraction-ui/react'."])
    expect(messages(`import x from '@refraction-ui/button/core'`)[0]).toContain("Import from '@refraction-ui/react'.")
  })

  it('reads a re-export like an import', () => {
    expect(rules(`export { Nope as Yes, Button } from '@refraction-ui/react'`)).toEqual(['unknown-export'])
  })

  it('leaves the other published packages alone', () => {
    expect(rules(`import { refractionPreset } from '@refraction-ui/tailwind-config'\nimport { Button } from '@refraction-ui/astro'`)).toEqual([])
  })
})

describe('controls', () => {
  it('names the components that replace one', () => {
    expect(find('const a = () => <div>\n  <button type="button">x</button>\n</div>')).toEqual([
      { rule: 'raw-control', severity: 'warning', line: 2, column: 3, message: '<button> is a plain HTML control. Use Button.', use: 'Button' },
    ])
    expect(messages('<input type="checkbox" />')).toEqual(['<input type="checkbox"> is a plain HTML control. Use Checkbox.'])
    expect(messages('<input type={kind} />')).toEqual(['<input> is a plain HTML control. Use Input.'])
  })

  it('says nothing about one the library has no component for, or that nobody sees', () => {
    expect(rules('<><textarea /><input type="hidden" /><input type="range" /><a href="/">x</a></>')).toEqual([])
  })
})

describe('components', () => {
  it('finds a second definition of one the library has', () => {
    expect(messages('export const Dialog = memo(() => null)\nfunction Sheet() {}\nclass Input {}\nexport { Sheet }\nexport default Input')).toHaveLength(3)
    expect(messages('export default function Dialog() {}\nexport class Sheet {}')).toHaveLength(2)
  })

  it('leaves a helper that stays inside its file alone', () => {
    expect(rules('function Dialog() {}\nconst Sheet = () => null\nexport { Other }\nexport { Input } from "./input"')).toEqual([])
  })

  it('does not mistake a value, an inner function or a wrapper for one', () => {
    expect(rules(`import { Button as Base } from '@refraction-ui/react'\nexport function Button() { return <Base /> }\nconst Dialog = 4\nfunction outer() { function Sheet() {} }`)).toEqual([])
  })
})

describe('colours', () => {
  it.each([
    ['<p className="p-2 text-zinc-500" />', 'text-zinc-500'],
    ['<p className={`hover:bg-red-50/40 ${a}`} />', 'bg-red-50/40'],
    ['const tone = "border-t-black"', 'border-t-black'],
    ['<p className="bg-[#fff]" />', 'bg-[#fff]'],
    ['<p style={{ border: "1px solid #ff0000" }} />', '#ff0000'],
    ['<p style={{ color: dark ? "rgba(0, 0, 0, .5)" : x }} />', 'rgba(0, 0, 0, .5)'],
  ])('finds the fixed colour in %s', (source, color) => {
    expect(messages(source)).toEqual([`${color} is a fixed colour. Use a token, listed by \`refraction tokens\`.`])
  })

  it.each(['<p className="bg-card text-primary/50 border-border" />', '<p style={{ color: "hsl(var(--primary))" }} />', '<a href="#fff">issue #123</a>', 'const text = "a red-500 engine"'])('accepts %s', (source) => {
    expect(rules(source)).toEqual([])
  })
})

describe('reading source', () => {
  it('reads an Astro file, with the lines it has on disk', () => {
    const source = `---\nimport { Nope } from '@refraction-ui/react'\nconst tone = 'text-red-500'\n---\n<!-- <button> -->\n<script>const a = '<button>'</script>\n<div class="bg-gray-100">\n  <button class="x" disabled>Go</button>\n</div>`
    expect(find(source, 'a.astro').map(({ rule, line, column }) => [rule, line, column])).toEqual([
      ['unknown-export', 2, 1],
      ['raw-color', 3, 14],
      ['raw-color', 7, 1],
      ['raw-control', 8, 3],
    ])
  })

  it('reads an Astro file without frontmatter', () => {
    expect(rules('<button>Go</button>', 'a.astro')).toEqual(['raw-control'])
  })

  it('reads casts in a .ts file, decorators and member elements', () => {
    expect(rules('const a = <string>b', 'a.ts')).toEqual([])
    expect(rules('@x class A { @y z = 1 }')).toEqual([])
    expect(rules('<><Menu.Item /><svg:path /></>')).toEqual([])
  })

  it('honours a comment for the next line and for the file', () => {
    expect(rules('// refraction-ignore-next-line raw-control -- it is a drag handle\nconst a = <button />\nconst b = <button />')).toEqual(['raw-control'])
    expect(rules('/* refraction-ignore-file raw-control, raw-color */\nconst a = <button className="bg-black" />')).toEqual([])
  })
})

describe('refraction check', () => {
  const app = (files: Record<string, string>, settings = {}) =>
    folder({ 'package.json': { name: 'app', dependencies: { '@refraction-ui/react': '2.0.0' }, refraction: settings }, ...installed(sampleCatalog()), '.gitignore': 'node_modules', ...files })

  it('exits with 1 for an error and 0 for a warning, unless it is strict', async () => {
    const warning = app({ 'src/a.tsx': 'const a = <button />' })
    expect((await refraction(['check'], { cwd: warning })).code).toBe(0)
    expect((await refraction(['check', '--strict'], { cwd: warning })).code).toBe(1)
    const error = app({ 'src/a.tsx': `import { Nope } from '@refraction-ui/react'` })
    const { code, out } = await refraction(['check'], { cwd: error })
    expect(code).toBe(1)
    expect(out).toContain('src/a.tsx:1:1 error unknown-export:')
    expect(out).toContain('1 file checked, 1 finding:\n  unknown-export: 1')
  })

  it('leaves out tests, stories and what the settings leave out', async () => {
    const button = 'const a = <button />'
    const cwd = app({ 'src/a.test.tsx': button, 'src/a.stories.tsx': button, '__tests__/b.tsx': button, '.storybook/stubs/e.tsx': button, 'legacy/c.tsx': button, 'src/d.tsx': `${button}\nconst b = "bg-black"` }, { check: { ignore: ['./legacy/'], off: ['raw-color'] } })
    const { json } = await refraction(['check', '--json'], { cwd })
    expect(json.findings.map((finding: { file: string; rule: string }) => [finding.file, finding.rule])).toEqual([['src/d.tsx', 'raw-control']])
  })

  it('checks only the paths and the rules it is given', async () => {
    const cwd = app({ 'src/a/x.tsx': '<button className="bg-black" />', 'src/b/y.tsx': '<button />' })
    const { json } = await refraction(['check', 'src/a', '--rule', 'raw-control', '--json'], { cwd })
    expect(json).toMatchObject({ files: 1, rules: { 'raw-control': 1 } })
  })

  it('lists the first 50 with errors first, and says how many it left out', async () => {
    const cwd = app({ 'src/a.tsx': `${'const a = <button />\n'.repeat(60)}import { Nope } from '@refraction-ui/react'` })
    const { json, out } = await refraction(['check', '--json'], { cwd }).then(async (first) => ({ json: first.json, out: (await refraction(['check'], { cwd })).out }))
    expect(json.findings).toHaveLength(50)
    expect(json.findings[0].rule).toBe('unknown-export')
    expect(json).toMatchObject({ omitted: 11, errors: 1, warnings: 60 })
    expect(out).toContain('11 more are not listed.')
    expect((await refraction(['check', '--all', '--json'], { cwd })).json).toMatchObject({ omitted: 0, findings: { length: 61 } })
    const summary = await refraction(['check', '--summary'], { cwd })
    expect(summary.out).toBe('1 file checked, 61 findings:\n  unknown-export: 1\n  raw-control: 60')
  })

  it('reports only the lines changed since a commit', async () => {
    const cwd = app({ 'src/a.tsx': 'const a = <button />\nconst b = 1\n', 'src/same.tsx': '<button />' })
    git(cwd, 'init', '-q')
    git(cwd, 'add', '.')
    git(cwd, 'commit', '-qm', 'first')
    writeFileSync(join(cwd, 'src/a.tsx'), 'const a = <button />\nconst b = <button />\n')
    writeFileSync(join(cwd, 'src/new.tsx'), '<button />')
    const { json } = await refraction(['check', '--since', 'HEAD', '--json'], { cwd })
    expect(json.findings.map((finding: { file: string; line: number }) => `${finding.file}:${finding.line}`)).toEqual(['src/a.tsx:2', 'src/new.tsx:1'])
    expect((await refraction(['check', '--since', 'nowhere'], { cwd })).code).toBe(2)
  })

  it('fails on a file it cannot read', async () => {
    const { code, out } = await refraction(['check'], { cwd: app({ 'src/a.tsx': 'const = (' }) })
    expect(code).toBe(1)
    expect(out).toContain('Could not read 1 file:\n  src/a.tsx:')
  })

  it('refuses a rule and settings it does not know', async () => {
    expect((await refraction(['check', '--rule', 'nope'], { cwd: app({}) })).err).toContain('The rules are unknown-export')
    expect((await refraction(['check'], { cwd: app({ 'a.tsx': '' }, { check: { off: 'raw-color' } }) })).err).toContain('must be a list of names')
  })
})
