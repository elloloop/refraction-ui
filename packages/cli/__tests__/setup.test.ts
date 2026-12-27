import { existsSync, readFileSync, readdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { assets, folder, installed, installedTypes, refraction, sampleCatalog, type Ran } from './support.js'

const library = '@refraction-ui/react'
const preset = { 'node_modules/@refraction-ui/tailwind-config/package.json': { name: '@refraction-ui/tailwind-config', version: '1.0.0' } }
const tailwind = (version = '4.0.0') => ({ 'node_modules/tailwindcss/package.json': { name: 'tailwindcss', version } })
const react = (version = '19.0.0') => ({ 'node_modules/react/package.json': { name: 'react', version } })
const manifest = (extra = {}) => ({ name: 'app', dependencies: { [library]: '^2.0.0' }, ...extra })
const theme = { [`node_modules/${library}/styles.css`]: ':root { --primary: 1; --primary-foreground: 1; --border: 1; --ring: 1; --radius: 1 }' }
const healthy = {
  'package.json': manifest(),
  ...installed(sampleCatalog()),
  ...theme,
  ...preset,
  ...tailwind(),
  ...react(),
  'tailwind.config.mjs': `import { refractionPreset } from '@refraction-ui/tailwind-config'\nexport default { presets: [refractionPreset], content: ['./node_modules/${library}/dist/**/*.js'] }`,
  'src/app.css': `@import 'tailwindcss';\n@import '${library}/styles.css';\n@config '../tailwind.config.mjs';\n* { border-color: hsl(var(--border)) }`,
}

type Found = { name: string; status: string; message: string; fix?: string }
const doctor = async (files: Record<string, string | object>, io = {}) => refraction(['doctor', '--json'], { cwd: folder(files), io })
const checks = ({ json }: Ran): Record<string, Found> => Object.fromEntries([...json.projects[0].checks, ...json.machine].map((check: Found) => [check.name, check]))
const latest = (version: string) => ({ fetch: (async () => Response.json({ version, dist: { tarball: '' } })) as unknown as typeof fetch })

describe('refraction doctor', () => {
  it('finds nothing wrong with an app that is set up', async () => {
    const ran = await doctor(healthy, latest('2.0.0'))
    expect(ran.code).toBe(0)
    expect(ran.json).toMatchObject({ problems: 0, warnings: 0 })
    expect(checks(ran)).toMatchObject({ latest: { status: 'ok' }, peer: { status: 'ok' }, classes: { status: 'ok' }, colours: { status: 'ok' }, tokens: { status: 'ok' }, borders: { status: 'ok' }, imports: { status: 'ok' } })
  })

  it('gives the same answer every time', async () => {
    const cwd = folder({ ...healthy, 'src/app.css': '', 'a.tsx': `import { Nope } from '${library}'` })
    const first = await refraction(['doctor', '--offline'], { cwd })
    expect((await refraction(['doctor', '--offline'], { cwd })).out).toBe(first.out)
  })

  it('needs no network, and asks npm for one thing when it may', async () => {
    const asked: string[] = []
    const fetch = (async (url: string) => (asked.push(String(url)), Response.json({ version: '2.1.0', dist: { tarball: '' } }))) as unknown as typeof globalThis.fetch
    const cwd = folder(healthy)
    await refraction(['doctor', '--offline'], { cwd, io: { fetch } })
    expect(asked).toEqual([])
    const ran = await refraction(['doctor', '--json'], { cwd, io: { fetch } })
    expect(asked).toEqual(['https://registry.npmjs.org/@refraction-ui%2Freact/latest'])
    expect(checks(ran).latest).toEqual({ name: 'latest', status: 'info', message: '2.1.0 is out.', fix: 'refraction update' })
    expect(checks(await doctor(healthy)).latest.message).toContain('Could not look up the latest version.')
  })

  it('says how to install what is missing', async () => {
    expect(checks(await doctor({ 'package.json': { name: 'x' }, 'pnpm-lock.yaml': '' })).library).toMatchObject({ status: 'fail', fix: `pnpm add ${library}` })
    expect(checks(await doctor({ 'package.json': manifest() })).library).toMatchObject({ status: 'fail', fix: 'npm install' })
    const { 'node_modules/tailwindcss/package.json': _, ...without } = healthy
    expect(checks(await doctor(without)).tailwind).toMatchObject({ status: 'fail', fix: 'npm install -D tailwindcss' })
  })

  it('checks what the library needs beside it', async () => {
    expect(checks(await doctor({ ...healthy, ...react('17.0.2') })).peer).toMatchObject({ status: 'fail', fix: 'npm install react@latest' })
    const { 'node_modules/react/package.json': _, ...without } = healthy
    expect(checks(await doctor(without)).peer.message).toBe('react >=18 is needed and is not installed.')
    const optional = { name: library, version: '2.0.0', peerDependencies: { react: '>=18' }, peerDependenciesMeta: { react: { optional: true } } }
    expect(checks(await doctor({ ...without, [`node_modules/${library}/package.json`]: optional })).peer).toBeUndefined()
  })

  it('finds each reason a component has no styles', async () => {
    const bare = checks(await doctor({ ...healthy, 'tailwind.config.mjs': 'export default {}', 'src/app.css': `@import 'tailwindcss';` }))
    expect(bare.classes).toMatchObject({ status: 'fail' })
    expect(bare.classes.fix).toContain(`./node_modules/${library}/dist/**/*.js`)
    expect(bare.colours).toMatchObject({ status: 'fail' })
    expect(bare.tokens).toMatchObject({ status: 'fail', message: '4 of the 4 colour tokens have no value: --primary, --primary-foreground, --border, --ring.' })
    expect(bare.borders).toMatchObject({ status: 'warn' })
  })

  it('does not ask a project with colours of its own for tokens nothing reads', async () => {
    const own = checks(await doctor({ ...healthy, 'tailwind.config.mjs': `export default { theme: { colors: { primary: 'red' } }, content: ['${library}'] }`, 'src/app.css': ':root { --primary: #fff }' }))
    expect(own.colours.status).toBe('ok')
    expect(own).not.toHaveProperty('tokens')
    expect(own).not.toHaveProperty('format')
    expect(own.reads).toMatchObject({ status: 'ok' })
  })

  it('says when a token holds a whole colour, which the preset can not read', async () => {
    const css = `${healthy['src/app.css']}\n/* --ring: #000; */\n:root { --brand: #1a2b3c; --primary: var(--brand); --border: 240 6% 92%; --loop: var(--loop) }\n.dark { --ring: rgb(0 0 0 / 0.5); --primary-foreground: var(--loop) }`
    const { format } = checks(await doctor({ ...healthy, 'src/app.css': css }))
    expect(format).toMatchObject({ status: 'fail', message: '2 colour tokens hold whole colours, and Refraction reads each as hsl(var(--name)): --primary (#1a2b3c), --ring (rgb(0 0 0 / 0.5)).' })
    expect(checks(await doctor({ ...healthy, 'src/app.css': `${healthy['src/app.css']}\n:root { --ring: white }` })).format.message).toContain('1 colour token holds a whole colour')
    expect(checks(await doctor(healthy))).not.toHaveProperty('format')
  })

  it('checks the tokens that the components used here read by name', async () => {
    // Another version than the command's own, so that it is this one that is read.
    const catalog = sampleCatalog({ version: '2.0.1' })
    catalog.components[0].reads = ['hsl(var(--primary))', 'var(--accent-2)']
    catalog.components[1].reads = ['var(--unused)']
    const uses = { ...healthy, ...installed(catalog), 'src/a.tsx': `import { Button } from '${library}'`, 'src/b.tsx': `import { Button, Sheet } from '${library}'` }
    const { reads } = checks(await doctor({ ...uses, 'src/app.css': `${healthy['src/app.css']}\n:root { --primary: var(--deep) ; --deep: #1a2b3c }` }))
    expect(reads).toMatchObject({
      status: 'warn',
      message: '2 tokens that components used here read by name have no value they can read:\nButton reads hsl(var(--primary)), and --primary is a whole colour here (#1a2b3c).\nButton reads var(--accent-2), and --accent-2 has no value here.',
    })
    // A whole colour is what a token read without hsl() should hold.
    expect(checks(await doctor({ ...uses, 'src/app.css': `${healthy['src/app.css']}\n:root { --accent-2: #1a2b3c }` })).reads.status).toBe('ok')
    expect(checks(await doctor({ ...uses, 'src/app.css': `${healthy['src/app.css']}\n:root { --primary: #000; --accent-2: 1 }` })).reads.message).toContain('1 token that components used here read by name has no value they can read:')
  })

  it('only warns when a preset it could not find may explain it', async () => {
    const lost = checks(await doctor({ ...healthy, 'tailwind.config.mjs': `import preset from 'gone'` }))
    expect(lost).toMatchObject({ classes: { status: 'warn' }, colours: { status: 'warn' } })
  })

  it('leaves the theme to the app for a package that apps use', async () => {
    expect(checks(await doctor({ ...healthy, 'package.json': { name: 'ui', peerDependencies: { [library]: '2' } } })).styles).toMatchObject({ status: 'info' })
    expect(checks(await doctor({ 'package.json': manifest(), ...installed(sampleCatalog()), ...react() })).styles.message).toContain('no stylesheet in this package')
  })

  it('knows that Tailwind 3 gives borders a colour itself', async () => {
    expect(checks(await doctor({ ...healthy, ...tailwind('3.4.0') })).borders).toBeUndefined()
  })

  it('lists the imports that will not work', async () => {
    const { code, out } = await refraction(['doctor', '--offline'], { cwd: folder({ ...healthy, 'src/a.tsx': `import { Buton } from '${library}'` }) })
    expect(code).toBe(1)
    expect(out).toContain(`  ✗ 1 import from Refraction will not work:\n    src/a.tsx:1 '${library}' 2.0.0 does not export Buton. Did you mean Button?\n      fix: refraction check`)
    expect(out).toContain('1 problem, 0 warnings.')
  })

  it('compares the versions in a workspace, and only counts what is fine', async () => {
    const pkg = (name: string, version: string) => Object.fromEntries(Object.entries({ ...healthy, 'package.json': manifest({ name }), ...installed(sampleCatalog({ version })) }).map(([path, content]) => [`apps/${name}/${path}`, content]))
    const cwd = folder({ 'package.json': { name: 'root' }, ...pkg('a', '2.0.0'), ...pkg('b', '2.1.0') })
    const { out } = await refraction(['doctor', '--offline'], { cwd })
    expect(out).toContain('a (apps/a)\n  ✓ 9 checks passed.')
    expect(out).toContain(`This workspace is on 2 versions:\n    ${library} 2.0.0: a\n    ${library} 2.1.0: b`)
    const same = folder({ 'package.json': { name: 'root' }, ...pkg('a', '2.0.0'), ...pkg('b', '2.0.0') })
    expect((await refraction(['doctor', '--offline'], { cwd: same })).out).toContain('Every package is on the same version.')
  })

  it('says once that versions from before the catalogue are checked by name', async () => {
    const without = Object.fromEntries(Object.entries(healthy).filter(([path]) => !path.endsWith('cli/catalog.json')))
    const old = { ...without, ...installedTypes('1.0.0') }
    expect(checks(await doctor(old)).tokens.message).toBe('The one colour token has a value.')
    const one = await refraction(['doctor', '--offline'], { cwd: folder(old) })
    expect(one.out).toContain(`  i ${library} 1.0.0 came without a catalogue. Names are read from its types; props are those of 2.0.0.\n      fix: refraction update`)
    const pkg = (name: string, files: Record<string, string | object>) => Object.fromEntries(Object.entries({ ...files, 'package.json': manifest({ name }) }).map(([path, content]) => [`apps/${name}/${path}`, content]))
    const { out } = await refraction(['doctor', '--offline'], { cwd: folder({ 'package.json': { name: 'root' }, ...pkg('a', old), ...pkg('b', old), ...pkg('c', healthy) }) })
    expect(out.match(/catalogue/g)).toHaveLength(1)
    expect(out).toContain('  i 2 packages here are on a version from before the catalogue. Their names are checked against their own types; props shown are a newer version\'s.\n      fix: Run `refraction update` in each.')
    const single = pkg('a', old)
    expect((await refraction(['doctor', '--offline'], { cwd: folder({ 'package.json': { name: 'root' }, ...single, ...pkg('c', healthy) }) })).out).toContain('1 package here is on a version from before the catalogue.')
  })

  it('says when there is no browser', async () => {
    expect(checks(await doctor(healthy, { env: { CHROME_PATH: '/nowhere' } })).browser).toMatchObject({ status: 'info', fix: 'Install Chrome, or set CHROME_PATH.' })
  })
})

describe('refraction init', () => {
  const bare = { 'package.json': manifest(), ...installed(sampleCatalog()), ...theme, ...preset, ...tailwind(), ...react() }

  it('makes doctor happy, and then has nothing left to do', async () => {
    const cwd = folder({ ...bare, 'src/app.css': `/* mine */\n@import 'tailwindcss';\nbody { margin: 0 }\n` })
    expect((await refraction(['doctor', '--offline'], { cwd })).code).toBe(1)
    const { code, out } = await refraction(['init'], { cwd })
    expect(code).toBe(0)
    expect(out).toContain('✓ added tailwind.config.mjs\n  ✓ edited src/app.css')
    expect(readFileSync(join(cwd, 'src/app.css'), 'utf8')).toContain(`/* mine */\n@import 'tailwindcss';\n@import '${library}/styles.css';\n@config '../tailwind.config.mjs';\nbody { margin: 0 }\n`)
    expect((await refraction(['doctor', '--offline', '--json'], { cwd })).json).toMatchObject({ problems: 0, warnings: 0 })
    const before = readFileSync(join(cwd, 'src/app.css'), 'utf8')
    expect((await refraction(['init'], { cwd })).out).toBe('Nothing to do: this project is set up.')
    expect(readFileSync(join(cwd, 'src/app.css'), 'utf8')).toBe(before)
  })

  it('leaves a config that somebody wrote to them, and says what to add', async () => {
    const cwd = folder({ ...bare, 'tailwind.config.js': 'module.exports = {}', 'app.css': '@tailwind base;\n@tailwind utilities;' })
    const { code, out } = await refraction(['init', '--no-skills'], { cwd })
    expect(code).toBe(1)
    expect(out).toContain(`In tailwind.config.js, add refractionPreset from '@refraction-ui/tailwind-config' to \`presets\` and './node_modules/${library}/dist/**/*.{js,ts,astro}' to \`content\`.`)
    expect(readFileSync(join(cwd, 'tailwind.config.js'), 'utf8')).toBe('module.exports = {}')
    expect(readFileSync(join(cwd, 'app.css'), 'utf8')).toBe(`@import '${library}/styles.css';\n@tailwind base;\n@tailwind utilities;`)
    expect(existsSync(join(cwd, '.claude'))).toBe(false)
  })

  it('says what it can not do by itself', async () => {
    expect((await refraction(['init'], { cwd: folder({ 'package.json': { name: 'x' }, 'pnpm-lock.yaml': '' }) })).out).toContain(`pnpm add ${library} tailwindcss @refraction-ui/tailwind-config`)
    expect((await refraction(['init'], { cwd: folder(bare) })).out).toContain('Add a stylesheet that has `@import "tailwindcss";`')
    const two = folder({ 'package.json': {}, 'a/package.json': manifest(), 'b/package.json': manifest() })
    expect((await refraction(['init'], { cwd: two })).err).toContain('Run this inside the one to set up.')
  })
})

describe('refraction create', () => {
  it('writes an app that has no placeholders left in it', async () => {
    const cwd = folder({ 'pnpm-lock.yaml': '' })
    const { out, code } = await refraction(['create', 'my-app'], { cwd })
    expect(code).toBe(0)
    expect(out).toContain('Next:\n  cd my-app\n  pnpm install\n  pnpm run dev')
    const read = (file: string) => readFileSync(join(cwd, 'my-app', file), 'utf8')
    expect(JSON.parse(read('package.json'))).toMatchObject({ name: 'my-app', dependencies: { [library]: '2.0.0' } })
    expect(existsSync(join(cwd, 'my-app/.gitignore'))).toBe(true)
    for (const file of readdirSync(join(cwd, 'my-app'), { recursive: true, withFileTypes: true })) {
      if (file.isFile()) expect(readFileSync(join(file.parentPath, file.name), 'utf8')).not.toContain('{{')
    }
  })

  it('makes an Astro app from the Astro package', async () => {
    const { json } = await refraction(['create', 'site', '--dry-run', '--json'], { cwd: folder(), assetsDir: assets(sampleCatalog({ framework: 'astro', package: '@refraction-ui/astro' })) })
    expect(json.files).toContain('astro.config.mjs')
  })

  it('writes nothing for a dry run, and nothing over what is there', async () => {
    const cwd = folder({ 'full/a.txt': 'mine' })
    expect((await refraction(['create', 'x', '--dry-run'], { cwd })).out).toContain('Would create x')
    expect(existsSync(join(cwd, 'x'))).toBe(false)
    expect((await refraction(['create', 'full'], { cwd })).err).toContain('full is not empty.')
    expect((await refraction(['create', 'full', '--force'], { cwd })).code).toBe(0)
    expect(readFileSync(join(cwd, 'full/a.txt'), 'utf8')).toBe('mine')
    expect((await refraction(['create', 'My App'], { cwd })).err).toContain('Give one with --name')
    expect((await refraction(['create', 'My App', '--name', 'my-app'], { cwd })).code).toBe(0)
  })
})

describe('refraction skills', () => {
  const skill = '.claude/skills/refraction-ui/SKILL.md'

  it('installs for the agents a project has, or for all of them', async () => {
    const cwd = folder({ 'package.json': {}, '.claude/settings.json': '{}' })
    expect((await refraction(['skills', 'add'], { cwd })).out).toBe(`added  ${skill}`)
    expect((await refraction(['skills', 'add'], { cwd })).out).toBe(`unchanged  ${skill}`)
    expect((await refraction(['skills', 'add'], { cwd: folder({ 'package.json': {} }) })).json).toBeUndefined()
    expect((await refraction(['skills', 'add', '--json'], { cwd: folder({ 'package.json': {} }) })).json.changes).toHaveLength(2)
    expect((await refraction(['skills', 'add', '--agent', 'agents', '--json'], { cwd })).json.changes[0].path).toContain('.agents')
  })

  it('updates one from another version, and keeps one that somebody edited', async () => {
    const cwd = folder({ 'package.json': {}, '.claude/settings.json': '{}' })
    const older = assets()
    writeFileSync(join(older, 'skills/refraction-ui/SKILL.md'), '---\nname: refraction-ui\n---\nOlder\n')
    await refraction(['skills', 'add'], { cwd, assetsDir: older })
    expect((await refraction(['skills', 'list'], { cwd })).out).toContain(`${skill}  outdated`)
    expect((await refraction(['doctor', '--offline'], { cwd })).out).toContain('is from another version')
    expect((await refraction(['skills', 'add'], { cwd })).out).toBe(`updated  ${skill}`)

    writeFileSync(join(cwd, skill), `${readFileSync(join(cwd, skill), 'utf8')}Ours\n`)
    const kept = await refraction(['skills', 'add'], { cwd })
    expect(kept).toMatchObject({ code: 1, out: expect.stringContaining('Replace it with --force.') })
    expect((await refraction(['skills', 'remove'], { cwd })).code).toBe(1)
    expect(existsSync(join(cwd, skill))).toBe(true)
    expect((await refraction(['skills', 'add', '--force'], { cwd })).out).toBe(`updated  ${skill}`)
    expect((await refraction(['skills', 'remove'], { cwd })).out).toBe(`removed  ${skill}`)
    expect((await refraction(['skills', 'remove'], { cwd })).out).toBe('Nothing to remove.')
  })

  it('refuses a skill and an agent it does not know', async () => {
    const cwd = folder({ 'package.json': {} })
    expect((await refraction(['skills', 'add', 'nope'], { cwd })).err).toContain('The skills are refraction-ui.')
    expect((await refraction(['skills', 'add', '--agent', 'nope'], { cwd })).err).toContain('The agents are claude, agents.')
  })

  it.each(['refraction-ui', 'refraction-ui-flutter'])('names only commands and options that exist: %s', async (name) => {
    const text = readFileSync(join(import.meta.dirname, '../skills', name, 'SKILL.md'), 'utf8')
    const cwd = folder()
    for (const [, command, rest] of text.matchAll(/`refraction ([a-z]+)([^`]*)`/g)) {
      const help = await refraction(['help', command], { cwd })
      expect(help.code, command).toBe(0)
      for (const [flag] of rest.matchAll(/--[a-z-]+/g)) expect(help.out, `${command} ${flag}`).toContain(flag)
    }
  })
})

describe('the command line', () => {
  const cwd = folder({ 'package.json': {} })

  it('prints help and the version', async () => {
    expect((await refraction(['--help'], { cwd })).out).toContain('doctor')
    expect((await refraction(['help', 'doctor'], { cwd })).out).toContain('--offline')
    expect((await refraction(['--version'], { cwd })).out).toBe(`${library} 2.0.0`)
  })

  it('exits with 2 for a mistake, and reports it as JSON when asked to', async () => {
    expect(await refraction(['nope'], { cwd })).toMatchObject({ code: 2, err: expect.stringContaining("unknown command 'nope'") })
    const { code, err } = await refraction(['search', 'a', '--limit', '0', '--json'], { cwd })
    expect(code).toBe(2)
    expect(err).toContain('"error":')
    expect(JSON.parse((await refraction(['show', 'nope', '--json'], { cwd })).err)).toMatchObject({ error: expect.stringContaining('no component called nope') })
  })

  it('asks for a newer Node instead of failing inside', async () => {
    expect(await refraction(['list'], { cwd, io: { nodeVersion: '20.11.0' } })).toMatchObject({ code: 2, err: 'error: This needs Node 22 or newer, and this is 20.11.0.' })
  })
})
