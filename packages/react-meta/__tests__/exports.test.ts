import { existsSync, readdirSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { describe, expect, it } from 'vitest'
import * as form from '../src/form.js'
import * as main from '../src/index.js'
import * as theme from '../src/theme.js'

const packages = resolve(__dirname, '../..')

/** Two components use one name for different looks: the second goes by another. */
const RENAMED: Record<string, string> = {
  'avatar-group/avatarVariants': 'avatarGroupAvatarVariants',
  'browser-chrome-mock/statusBadgeVariants': 'browserStatusBadgeVariants',
  'diff-viewer/sidebarItemVariants': 'diffViewerSidebarItemVariants',
  'diff-viewer/sidebarVariants': 'diffViewerSidebarVariants',
  'slide-viewer/progressBarVariants': 'slideViewerProgressBarVariants',
  'version-selector/optionVariants': 'versionSelectorOptionVariants',
}

const exported: Record<string, unknown> = { ...form, ...theme, ...main }

const entry = (name: string) =>
  ['index.ts', 'index.tsx'].map((file) => join(packages, name, 'src', file)).find((file) => existsSync(file))

/** Every component: a package with a React half. */
const components = readdirSync(packages).filter((name) => entry(name) && entry(`react-${name}`))

const isStyle = ([name, value]: [string, unknown]) =>
  (/Variants$/.test(name) && typeof value === 'function') ||
  (/Tokens$/.test(name) && typeof value === 'object')

describe('the style functions and contracts @refraction-ui/react exports', () => {
  it.each(components)('has those of %s', async (name) => {
    for (const source of [name, `react-${name}`]) {
      const styles = Object.entries(await import(/* @vite-ignore */ entry(source)!)).filter(isStyle)
      const missing = styles
        .map(([style, value]) => ({ style: RENAMED[`${name}/${style}`] ?? style, value }))
        .filter(({ style, value }) => exported[style] !== value)
        .map(({ style }) => style)
      expect(missing, `add these to packages/react-${name}/src/index.ts, or to an explicit list here`).toEqual([])
    }
  })
})
