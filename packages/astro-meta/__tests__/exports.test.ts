import { readFileSync, readdirSync, existsSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { describe, expect, it } from 'vitest'

const packages = resolve(__dirname, '../..')
const docs = resolve(packages, '../docs-site/src/app/components')

/** Parts another part of the same package draws; nobody imports them. */
const INTERNAL = new Set([
  'astro-charts/ChartSvg',
  'astro-data-table/DataTableRows',
  'astro-file-tree/FileTreeItems',
  'astro-file-upload/FileUploadItem',
  'astro-sidebar/SidebarLink',
  'astro-thread-view/ThreadMessage',
  'astro-video-grid/Tile',
  'astro-wizard/CheckIcon',
])

const adapters = readdirSync(packages).filter(
  (name) =>
    name.startsWith('astro-') &&
    name !== 'astro-meta' &&
    existsSync(join(packages, name, 'src/index.ts')),
)
const index = (name: string) => readFileSync(join(packages, name, 'src/index.ts'), 'utf8')

describe('what @refraction-ui/astro exports', () => {
  it.each(adapters)('%s exports each of its components', (name) => {
    const source = index(name)
    const missing = readdirSync(join(packages, name, 'src'))
      .filter((file) => file.endsWith('.astro'))
      .filter((file) => !INTERNAL.has(`${name}/${file.slice(0, -'.astro'.length)}`))
      .filter((file) => !source.includes(`'./${file}'`))
    expect(missing).toEqual([])
  })

  it.each(adapters)('%s asks for each package it imports', (name) => {
    const { name: own, dependencies = {}, peerDependencies = {} } = JSON.parse(
      readFileSync(join(packages, name, 'package.json'), 'utf8'),
    )
    const asked = new Set([own, ...Object.keys(dependencies), ...Object.keys(peerDependencies)])
    const missing = readdirSync(join(packages, name, 'src'), { recursive: true, encoding: 'utf8' })
      .filter((file) => /\.(astro|ts)$/.test(file) && !file.endsWith('.stories.ts'))
      .flatMap((file) => [...readFileSync(join(packages, name, 'src', file), 'utf8').matchAll(/(?:from|import) '((?:@[\w-]+\/)?[\w-]+)[^']*'/g)])
      .map(([, wanted]) => wanted)
      .filter((wanted) => !asked.has(wanted))
    expect([...new Set(missing)]).toEqual([])
  })

  it('gives no two components one name, which would drop both', () => {
    const owners = new Map<string, string[]>()
    for (const name of adapters)
      for (const [, exported] of index(name).matchAll(/default as (\w+)/g))
        owners.set(exported, [...(owners.get(exported) ?? []), name])
    expect([...owners].filter(([, names]) => names.length > 1)).toEqual([])
  })

  it('has every component the docs import', () => {
    const exported = new Set(
      adapters.flatMap((name) => [...index(name).matchAll(/default as (\w+)/g)].map((m) => m[1])),
    )
    const wrong: string[] = []
    for (const page of readdirSync(docs, { recursive: true, encoding: 'utf8' })) {
      if (!page.endsWith('.tsx')) continue
      const source = readFileSync(join(docs, page), 'utf8')
      for (const [, names] of source.matchAll(/import \{([^}]*)\} from '@refraction-ui\/astro'/g))
        for (const name of names.split(',').map((part) => part.trim()))
          if (/^[A-Z]/.test(name) && !exported.has(name)) wrong.push(`${page}: ${name}`)
    }
    expect(wrong).toEqual([])
  })
})
