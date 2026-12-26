import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { beforeAll, describe, expect, it } from 'vitest'

const packages = resolve(__dirname, '../..')
/** The copies that ship: the same modules for the package's entry and for each core. */
const dist = resolve(__dirname, '../dist')

/** Two components use one name for different looks: the second goes by another. */
const RENAMED: Record<string, string> = {
  'avatar-group/avatarVariants': 'avatarGroupAvatarVariants',
  'browser-chrome-mock/statusBadgeVariants': 'browserStatusBadgeVariants',
  'diff-viewer/sidebarItemVariants': 'diffViewerSidebarItemVariants',
  'diff-viewer/sidebarVariants': 'diffViewerSidebarVariants',
  'slide-viewer/progressBarVariants': 'slideViewerProgressBarVariants',
  'version-selector/optionVariants': 'versionSelectorOptionVariants',
}

/** Every component whose Astro half draws with its core. */
const components = readdirSync(packages).filter((name) => {
  const half = join(packages, `astro-${name}`, 'package.json')
  return existsSync(half) && readFileSync(half, 'utf8').includes(`"@refraction-ui/${name}"`)
})

const isStyle = ([name, value]: [string, unknown]) =>
  (/Variants$/.test(name) && typeof value === 'function') ||
  (/Tokens$/.test(name) && typeof value === 'object')

describe('the style functions and contracts @refraction-ui/astro exports', () => {
  let exported: Record<string, unknown>

  // Every component of the package is loaded here, which takes longer than one test may.
  beforeAll(async () => {
    exported = await import(/* @vite-ignore */ join(dist, 'index.ts'))
  }, 60_000)

  it.each(components)('has those of %s', async (name) => {
    const core = await import(/* @vite-ignore */ join(dist, name, 'index.ts'))
    const missing = Object.entries(core)
      .filter(isStyle)
      .map(([style, value]) => ({ style: RENAMED[`${name}/${style}`] ?? style, value }))
      .filter(({ style, value }) => exported[style] !== value)
      .map(({ style }) => style)
    expect(missing, `add these to packages/astro-${name}/src/index.ts`).toEqual([])
  })
})
