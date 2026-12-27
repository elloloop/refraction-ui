import { spawnSync } from 'node:child_process'
import { accessSync, constants, existsSync, readdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { docs, FLUTTER, flutterApp, MAIN, sampleApi } from './flutter-support.js'
import { folder, guideFiles } from './support.js'

// The built files, because what is published is the build. They are loaded by path, so that
// the types can be checked before anything is built.
const built = new URL('../dist/embed.js', import.meta.url).href

/** The guides, which name components this tiny library does not have. */
function guides() {
  const dir = folder(Object.fromEntries(Object.entries(guideFiles()).map(([path, text]) => [path, text.replace(/^components: .*$/m, 'components: []')])))
  return { guidesDir: join(dir, 'guides'), layoutsDir: join(dir, 'layouts') }
}

describe('embedCli', () => {
  it('puts a command into a package that runs with nothing else installed', async () => {
    const { BIN_FILE, embedCli } = (await import(built)) as typeof import('../src/embed.js')
    const dir = folder({
      'react.d.ts': 'export interface ReactElement { type: string }',
      'dist/index.d.ts': `import type { ReactElement } from '../react.js'\n/** Says hello. */\nexport declare function Hello(props: { to: string }): ReactElement`,
      'theme.css': ':root { --primary: 1 2% 3%; }',
      'cli/old.js': '',
    })
    const catalog = embedCli({ packageDir: dir, framework: 'react', package: '@refraction-ui/react', version: '1.2.3', entries: { '@refraction-ui/react': join(dir, 'dist/index.d.ts') }, docsDir: dir, docsUrl: 'https://example.com', stylesheet: join(dir, 'theme.css'), colors: {}, codeOf: () => [], ...guides() })
    expect(catalog.exports).toEqual({ Hello: ['@refraction-ui/react'] })
    expect(existsSync(join(dir, 'cli/old.js'))).toBe(false)
    accessSync(join(dir, 'cli', BIN_FILE), constants.X_OK)

    writeFileSync(join(dir, 'package.json'), '{"type":"module"}')
    const ran = spawnSync(process.execPath, [join(dir, 'cli', BIN_FILE), '--version'], { cwd: dir, encoding: 'utf8' })
    expect(ran).toMatchObject({ status: 0, stdout: '@refraction-ui/react 1.2.3\n', stderr: '' })
    expect(spawnSync(process.execPath, [join(dir, 'cli', BIN_FILE), 'nope'], { cwd: dir }).status).toBe(2)
    // A package brings what is about its own framework, and nobody else's.
    expect(readdirSync(join(dir, 'cli/skills'))).toEqual(['refraction-ui'])
    expect(readdirSync(join(dir, 'cli/templates'))).toEqual(['vite'])
    expect(spawnSync(process.execPath, [join(dir, 'cli', BIN_FILE), 'guide', 'order-list'], { cwd: dir, encoding: 'utf8' })).toMatchObject({ status: 0, stdout: expect.stringContaining('```tsx'), stderr: '' })
  })

  it('refuses a guide that names a component the React package does not have', async () => {
    const { embedCli } = (await import(built)) as typeof import('../src/embed.js')
    const dir = folder({ ...guideFiles(), 'dist/index.d.ts': 'export {}', 'theme.css': ':root { --primary: 1 2% 3%; }' })
    const embed = () => embedCli({ packageDir: dir, framework: 'react', package: '@refraction-ui/react', version: '1.2.3', entries: { '@refraction-ui/react': join(dir, 'dist/index.d.ts') }, docsDir: dir, docsUrl: 'https://example.com', stylesheet: join(dir, 'theme.css'), colors: {}, codeOf: () => [], guidesDir: join(dir, 'guides'), layoutsDir: join(dir, 'layouts') })
    expect(embed).toThrow('order-list: there is no component data-table.')
    expect(existsSync(join(dir, 'cli'))).toBe(false)
  })

  it('puts the same command into a Flutter package, with the catalogue of its widgets', async () => {
    const { BIN_FILE, embedFlutterCli } = (await import(built)) as typeof import('../src/embed.js')
    const dir = folder({ 'pubspec.yaml': `name: ${FLUTTER}\nversion: 1.0.0\n`, 'cli/old.js': '' })
    const catalog = embedFlutterCli({ packageDir: dir, api: sampleApi(), docsDir: docs(), ...guides() })
    expect(catalog).toMatchObject({ package: FLUTTER, version: '1.0.0', framework: 'flutter' })
    expect(existsSync(join(dir, 'cli/old.js'))).toBe(false)
    expect(readdirSync(join(dir, 'cli/skills'))).toEqual(['refraction-ui-flutter'])
    expect(readdirSync(join(dir, 'cli/templates'))).toEqual(['flutter'])
    // Nothing in there is a file a Dart tool reads as the package's own: no pubspec, no analysis options, no .dart.
    const held = readdirSync(join(dir, 'cli'), { recursive: true, withFileTypes: true }).filter((file) => file.isFile()).map((file) => file.name)
    expect(held.filter((name) => /\.dart$|^pubspec\.yaml$|^analysis_options\.yaml$/.test(name))).toEqual([])
    expect(held).toEqual(expect.arrayContaining(['pubspec.yaml.tmpl', 'main.dart.tmpl', 'widget_test.dart.tmpl']))

    // Started in an app, as the package's Dart entry point starts it.
    const ran = spawnSync(process.execPath, [join(dir, 'cli', BIN_FILE), 'show', 'button'], { cwd: flutterApp({}, catalog), encoding: 'utf8' })
    expect(ran).toMatchObject({ status: 0, stderr: '' })
    expect(ran.stdout).toContain(`import '${MAIN}';`)
    expect(catalog.guides?.find(({ kind }) => kind === 'layout')?.code?.framework).toBe('flutter')
  })
})
