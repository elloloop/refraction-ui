import { spawnSync } from 'node:child_process'
import { accessSync, constants, existsSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { describe, expect, it } from 'vitest'
import { folder } from './support.js'

// The built files, because what is published is the build. They are loaded by path, so that
// the types can be checked before anything is built.
const built = new URL('../dist/embed.js', import.meta.url).href

describe('embedCli', () => {
  it('puts a command into a package that runs with nothing else installed', async () => {
    const { BIN_FILE, embedCli } = (await import(built)) as typeof import('../src/embed.js')
    const dir = folder({
      'react.d.ts': 'export interface ReactElement { type: string }',
      'dist/index.d.ts': `import type { ReactElement } from '../react.js'\n/** Says hello. */\nexport declare function Hello(props: { to: string }): ReactElement`,
      'theme.css': ':root { --primary: 1 2% 3%; }',
      'cli/old.js': '',
    })
    const catalog = embedCli({ packageDir: dir, framework: 'react', package: '@refraction-ui/react', version: '1.2.3', entries: { '@refraction-ui/react': join(dir, 'dist/index.d.ts') }, docsDir: dir, docsUrl: 'https://example.com', stylesheet: join(dir, 'theme.css'), colors: {}, codeOf: () => [] })
    expect(catalog.exports).toEqual({ Hello: ['@refraction-ui/react'] })
    expect(existsSync(join(dir, 'cli/old.js'))).toBe(false)
    accessSync(join(dir, 'cli', BIN_FILE), constants.X_OK)

    writeFileSync(join(dir, 'package.json'), '{"type":"module"}')
    const ran = spawnSync(process.execPath, [join(dir, 'cli', BIN_FILE), '--version'], { cwd: dir, encoding: 'utf8' })
    expect(ran).toMatchObject({ status: 0, stdout: '@refraction-ui/react 1.2.3\n', stderr: '' })
    expect(spawnSync(process.execPath, [join(dir, 'cli', BIN_FILE), 'nope'], { cwd: dir }).status).toBe(2)
  })
})
