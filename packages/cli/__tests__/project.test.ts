import { mkdirSync, symlinkSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { gzipSync } from 'node:zlib'
import { describe, expect, it } from 'vitest'
import type { Catalog } from '../src/catalog/types.js'
import { changedLines, listFiles } from '../src/project/files.js'
import { findInstalled, installCommand, packageManagerOf, readManifest } from '../src/project/packages.js'
import { findProjects } from '../src/project/project.js'
import { compareVersions, readTarFile } from '../src/project/registry.js'
import { colorSource, definedTokens, fullColorOf, readStyles, scansLibrary, setsBorderColor, tokenValues } from '../src/project/styles.js'
import { folder, git, installed, installedTypes, refraction, sampleCatalog } from './support.js'

const uses = (version = '^2.0.0') => ({ dependencies: { '@refraction-ui/react': version } })

describe('files', () => {
  it('lists what git would commit, or everything without git, and never a build', () => {
    const files = { '.gitignore': 'secret.txt', 'secret.txt': '', 'a.ts': '', 'dist/b.js': '', 'node_modules/c/d.js': '', 'src/e.ts': '' }
    const plain = folder(files)
    expect(listFiles(plain)).toEqual(['.gitignore', 'a.ts', 'secret.txt', 'src/e.ts'])
    git(plain, 'init', '-q')
    expect(listFiles(plain)).toEqual(['.gitignore', 'a.ts', 'src/e.ts'])
  })

  it('reads the changed lines relative to the folder it is asked about', () => {
    const dir = folder({ 'app/a.ts': '1\n2\n3\n', 'other/b.ts': '1\n' })
    git(dir, 'init', '-q')
    git(dir, 'add', '.')
    git(dir, 'commit', '-qm', 'first')
    writeFileSync(join(dir, 'app/a.ts'), '1\nnew\n2\n3\nnew\n')
    writeFileSync(join(dir, 'other/b.ts'), 'new\n')
    expect(changedLines(join(dir, 'app'), 'HEAD')).toEqual(new Map([['a.ts', new Set([2, 5])]]))
  })
})

describe('findProjects', () => {
  it('is the package it runs in, without the files of packages inside it', () => {
    const dir = folder({ 'package.json': { name: 'app', ...uses() }, 'src/a.tsx': '', 'inner/package.json': { name: 'inner' }, 'inner/b.tsx': '' })
    const [project] = findProjects(join(dir, 'src'))
    expect(project).toMatchObject({ name: 'app', dir, library: '@refraction-ui/react', files: ['package.json', 'src/a.tsx'] })
  })

  it('is every package that uses Refraction, at the root of a workspace that does not', () => {
    const dir = folder({ 'package.json': { name: 'root' }, 'apps/a/package.json': { name: 'a', ...uses() }, 'apps/b/package.json': { name: 'b' }, 'apps/c/package.json': { peerDependencies: { '@refraction-ui/astro': '1' } } })
    expect(findProjects(dir).map(({ name, library }) => [name, library])).toEqual([['a', '@refraction-ui/react'], ['c', '@refraction-ui/astro']])
  })

  it('needs a package.json that can be read', async () => {
    expect((await refraction(['describe'], { cwd: folder() })).err).toContain('No package.json at or above')
    expect(() => readManifest(folder({ 'package.json': '{' }))).toThrow('is not valid JSON')
  })
})

describe('packages', () => {
  it('follows the link a workspace makes', () => {
    const dir = folder({ 'store/react/package.json': { version: '1.0.0' } })
    mkdirSync(join(dir, 'app/node_modules'), { recursive: true })
    symlinkSync(join(dir, 'store/react'), join(dir, 'app/node_modules/react'))
    expect(findInstalled(join(dir, 'app'), 'react')).toEqual({ name: 'react', version: '1.0.0', dir: join(dir, 'store/react'), link: join(dir, 'app/node_modules/react') })
  })

  it('knows the package manager from package.json and then from the lockfile', () => {
    expect(packageManagerOf(folder({ 'package.json': { packageManager: 'yarn@4.1.0' }, 'pnpm-lock.yaml': '' }))).toBe('yarn')
    expect(packageManagerOf(folder({ 'bun.lock': '' }))).toBe('bun')
    expect(packageManagerOf(folder())).toBe('npm')
    expect(installCommand('npm', ['a'], true)).toBe('npm install -D a')
    expect(installCommand('pnpm', ['a', 'b'])).toBe('pnpm add a b')
  })
})

describe('compareVersions', () => {
  it.each([['1.2.3', '1.10.0'], ['1.0.0-beta.2', '1.0.0-beta.10'], ['1.0.0-rc.1', '1.0.0'], ['0.9', '1.0.0+build']])('%s is older than %s', (older, newer) => {
    expect(compareVersions(older, newer)).toBeLessThan(0)
    expect(compareVersions(newer, older)).toBeGreaterThan(0)
    expect(compareVersions(newer, newer)).toBe(0)
  })
})

/** A tar file as npm writes one. */
function tar(files: Record<string, string>, { longNames = false } = {}): Buffer {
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

describe('readTarFile', () => {
  it('finds a file after others, also when its path is in a record of its own', () => {
    const files = { 'package/a.txt': 'x'.repeat(600), 'package/cli/catalog.json': '{"a":1}' }
    expect(readTarFile(tar(files), 'package/cli/catalog.json')).toBe('{"a":1}')
    expect(readTarFile(tar(files, { longNames: true }), 'package/cli/catalog.json')).toBe('{"a":1}')
    expect(readTarFile(tar(files), 'package/none')).toBeUndefined()
  })
})

describe('readStyles', () => {
  const styles = (files: Record<string, string | object>) => {
    const dir = folder({ 'package.json': { name: 'app', ...uses() }, ...files })
    return readStyles(findProjects(dir)[0])
  }

  it('follows imports into packages, and finds tokens in all of them', () => {
    const found = styles({
      'src/app.css': `@import 'theme/base.css';\n@import './local.css';\n@config '../config/tw.mjs';`,
      'src/local.css': ':root { --b: 2 }',
      'src/page.astro': '<style>:root { --c: 3 }</style>',
      'src/main.ts': `import 'theme/extra.css'`,
      'config/tw.mjs': `import { refractionPreset } from '@refraction-ui/tailwind-config'`,
      'node_modules/theme/package.json': { name: 'theme', version: '1.0.0' },
      'node_modules/theme/base.css': ':root { --a: 1 }',
      'node_modules/theme/extra.css': ':root { --d: 4 }',
    })
    expect([...definedTokens(found)].sort()).toEqual(['--a', '--b', '--c', '--d'])
    expect(colorSource(found)).toBe('preset')
  })

  it('finds a stylesheet that a package publishes for bundlers alone', () => {
    const found = styles({
      'src/app.css': `@import 'theme/base.css';\n@import '@scope/theme/dark.css';\n@import 'theme/gone.css';`,
      'node_modules/theme/package.json': { name: 'theme', version: '1.0.0', exports: { './base.css': { import: './base.css' } } },
      'node_modules/theme/base.css': ':root { --a: #fff; --b: var(--a); --c: var(--c) }',
      'node_modules/@scope/theme/package.json': { name: '@scope/theme', version: '1.0.0', exports: { './dark.css': { import: './dark.css' } } },
      'node_modules/@scope/theme/dark.css': '.dark { --a: 1 2% 3% }',
    })
    expect(tokenValues(found)).toEqual(new Map([['--a', ['#fff', '1 2% 3%']], ['--b', ['var(--a)']], ['--c', ['var(--c)']]]))
    expect(fullColorOf(tokenValues(found), '--b')).toBe('#fff')
    expect(fullColorOf(tokenValues(found), '--c')).toBeUndefined()
    expect(fullColorOf(tokenValues(found), '--d')).toBeUndefined()
  })

  it('follows presets, and knows when it could not', () => {
    const own = styles({ 'tailwind.config.js': `module.exports = { presets: [require('./preset')] }`, 'preset.js': `module.exports = { theme: { colors: { primary: 'var(--p)' } } }` })
    expect(colorSource(own)).toBe('own')
    const lost = styles({ 'tailwind.config.js': `module.exports = { presets: [require('gone')] }` })
    expect(colorSource(lost)).toBe('unknown')
    const none = styles({ 'tailwind.config.js': `const path = require('path')\n// presets: [refractionPreset]\nmodule.exports = { /* primary: 1 */ }` })
    expect(colorSource(none)).toBe('none')
  })

  it('does not take the start of a glob for a comment', () => {
    expect(scansLibrary(styles({ 'tailwind.config.js': `module.exports = { content: ['./src/**/*.tsx', './node_modules/@refraction-ui/react/dist/**/*.js'] }` }), '@refraction-ui/react')).toBe(true)
    expect(scansLibrary(styles({ 'a.css': `@source "../node_modules/@refraction-ui/react/dist";` }), '@refraction-ui/react')).toBe(true)
    expect(scansLibrary(styles({ 'tailwind.config.js': `module.exports = { content: ['./src'] } // @refraction-ui/react` }), '@refraction-ui/react')).toBe(false)
  })

  it('knows a border colour that a base style sets', () => {
    expect(setsBorderColor(styles({ 'a.css': '* { @apply border-border; }' }))).toBe(true)
    expect(setsBorderColor(styles({ 'a.css': '* { border-color: red }' }))).toBe(true)
    expect(setsBorderColor(styles({ 'a.css': '* { transition: border-color 1s }' }))).toBe(false)
  })
})

describe('refraction describe and info', () => {
  it('lists what each package uses, most used first', async () => {
    const cwd = folder({
      'package.json': { name: 'app', ...uses() },
      ...installed(sampleCatalog()),
      'a.tsx': `import { Button, Input, type ButtonProps } from '@refraction-ui/react'`,
      'b.tsx': `import { Button } from '@refraction-ui/react'\nimport * as R from '@refraction-ui/react'`,
    })
    const { json } = await refraction(['describe', '--json'], { cwd })
    expect(json.projects[0]).toMatchObject({ version: '2.0.0', uses: [{ name: 'Button', files: ['a.tsx', 'b.tsx'] }, { name: 'Input', files: ['a.tsx'] }] })
    expect((await refraction(['describe'], { cwd })).out).toBe('app (.): @refraction-ui/react 2.0.0\n  Button  2 files\n  Input   1 file')
    expect((await refraction(['describe'], { cwd: folder({ 'package.json': { name: 'x' } }) })).out).toBe('x (.): does not use Refraction')
  })

  it('prints one field for a script', async () => {
    const cwd = folder({ 'package.json': { name: 'app' }, 'yarn.lock': '' })
    expect((await refraction(['info', 'package-manager'], { cwd })).out).toBe('yarn')
    expect((await refraction(['info', '--json'], { cwd })).json).toMatchObject({ project: cwd, node: '22.0.0', react: 'not installed' })
    expect((await refraction(['info', 'nope'], { cwd })).err).toContain('The fields are cli,')
  })
})

describe('refraction update', () => {
  const registry = (version: string, files: Record<string, string>) =>
    (async (url: string) => (String(url).endsWith('.tgz') ? new Response(gzipSync(tar(files))) : Response.json({ version, dist: { tarball: 'https://npm.test/x.tgz' } }))) as unknown as typeof fetch
  const app = (catalog: Catalog | string) => folder({ 'package.json': { name: 'app', ...uses() }, 'pnpm-lock.yaml': '', ...installed(catalog), 'a.tsx': `import { Button, Input } from '@refraction-ui/react'` })
  const newer = () => {
    const catalog = sampleCatalog({ version: '3.0.0' })
    catalog.components[0].parts[0].props = [{ name: 'variant', type: '"default"', required: false }, { name: 'size', type: 'string', required: false }]
    catalog.components.push({ ...catalog.components[1], id: 'switch' })
    return { 'package/cli/catalog.json': JSON.stringify(catalog) }
  }

  it('says what breaks and where, and edits nothing', async () => {
    const { code, out } = await refraction(['update'], { cwd: app(sampleCatalog()), io: { fetch: registry('3.0.0', newer()) } })
    expect(code).toBe(0)
    expect(out).toContain('@refraction-ui/react 2.0.0 → 3.0.0')
    expect(out).toContain('Needs a change in your code:\n  Button (a.tsx)\n    variant was "default" | "outline" and is now "default"\n    loading was removed')
    expect(out).toContain('Button: size')
    expect(out).toContain('New components:\n  switch')
    expect(out).toContain('pnpm add @refraction-ui/react@3.0.0')
  })

  it('says so when nothing that is used changed', async () => {
    const same = { 'package/cli/catalog.json': JSON.stringify(sampleCatalog({ version: '3.0.0' })) }
    expect((await refraction(['update'], { cwd: app(sampleCatalog()), io: { fetch: registry('3.0.0', same) } })).out).toContain('Nothing you use was removed')
    expect((await refraction(['update'], { cwd: app(sampleCatalog()), io: { fetch: registry('2.0.0', same) } })).out).toContain('is the version you asked for already')
  })

  it('says which version can not be compared', async () => {
    expect((await refraction(['update'], { cwd: app('1.0.0'), io: { fetch: registry('3.0.0', newer()) } })).out).toContain('1.0.0 has no catalogue')
    expect((await refraction(['update'], { cwd: app(sampleCatalog()), io: { fetch: registry('3.0.0', {}) } })).out).toContain('3.0.0 has no catalogue')
  })

  it('compares the names of a version that came without a catalogue', async () => {
    const cwd = folder({
      'package.json': { name: 'app', ...uses() },
      ...installedTypes('1.0.0'),
      'src/a.tsx': `import { Button, Old } from '@refraction-ui/react'`,
      // Written here while 1.0.0 had none; a helper that stays in its file is nobody else's.
      'src/sheet.tsx': 'export function Sheet() {}\nfunction Checkbox() {}\nexport function Button() {}\nexport function Mine() {}',
    })
    const { out, json } = await refraction(['update', '--json'], { cwd, io: { fetch: registry('3.0.0', newer()) } })
    expect(json).toMatchObject({ compared: 'names', changes: [{ name: 'Old', breaking: ['is no longer exported'], files: ['src/a.tsx'] }], replaced: [{ name: 'Sheet', file: 'src/sheet.tsx' }] })
    expect(json.newComponents).toEqual(['checkbox', 'data-table', 'dialog', 'sheet', 'switch'])
    const text = (await refraction(['update'], { cwd, io: { fetch: registry('3.0.0', newer()) } })).out
    expect(text).toContain('Needs a change in your code:\n  Old (src/a.tsx)\n    is no longer exported')
    expect(text).toContain('1.0.0 came without a catalogue, so props are not compared.')
    expect(text).toContain('Now in Refraction, and written here too:\n  Sheet (src/sheet.tsx)')
    expect(out).toContain('"compared": "names"')

    const fine = folder({ 'package.json': { name: 'app', ...uses() }, ...installedTypes('1.0.0'), 'src/a.tsx': `import { Button } from '@refraction-ui/react'` })
    expect((await refraction(['update'], { cwd: fine, io: { fetch: registry('3.0.0', newer()) } })).out).toContain('Every name you import is still exported.')
  })

  it('explains what stopped it', async () => {
    expect((await refraction(['update'], { cwd: app(sampleCatalog()) })).err).toContain('Could not reach registry.npmjs.org: there is no network in this test.')
    const missing = (async () => new Response('', { status: 404 })) as unknown as typeof fetch
    expect((await refraction(['update', '--to', '9'], { cwd: app(sampleCatalog()), io: { fetch: missing, env: { npm_config_registry: 'https://npm.test/' } } })).err).toContain('https://npm.test/@refraction-ui%2Freact/9 answered 404.')
    expect((await refraction(['update', '--to', '../../other'], { cwd: app(sampleCatalog()), io: { fetch: missing } })).err).toContain('https://registry.npmjs.org/@refraction-ui%2Freact/..%2F..%2Fother answered 404.')
    expect((await refraction(['update'], { cwd: folder({ 'package.json': {} }) })).err).toContain('Refraction is not installed here.')
    const two = folder({ 'package.json': {}, 'a/package.json': uses(), 'b/package.json': uses() })
    expect((await refraction(['update'], { cwd: two })).err).toContain('2 packages here use Refraction.')
  })
})
