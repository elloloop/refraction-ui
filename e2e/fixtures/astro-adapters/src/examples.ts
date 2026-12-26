import { adaptersIn, type Twin } from '../../../../packages/astro-meta/__tests__/to-astro'

/**
 * The examples that the sweep in packages/astro-meta/__tests__ compares with
 * React, for a page to draw.
 */
type Loaders = Record<string, () => Promise<Record<string, unknown>>>
const previews: Loaders = import.meta.glob('../../../../docs-site/src/app/components/*/preview.tsx')
const own: Loaders = import.meta.glob('../../../../packages/astro-meta/__tests__/examples/*.tsx')
const reactIndexes: Loaders = import.meta.glob(['../../../../packages/react-*/src/index.{ts,tsx}', '!../../../../packages/react-meta/**'])
const astroIndexes: Loaders = import.meta.glob(['../../../../packages/astro-*/src/index.ts', '!../../../../packages/astro-meta/**'])
const sources: Record<string, string | undefined> = {
  // With the helpers that the previews share.
  ...import.meta.glob<string>('../../../../docs-site/src/app/components/{*,*/*}.{ts,tsx}', { query: '?raw', import: 'default', eager: true }),
  ...import.meta.glob<string>('../../../../packages/astro-meta/__tests__/examples/*.tsx', { query: '?raw', import: 'default', eager: true }),
}

const slugOf = (path: string) => path.split('/packages/astro-')[1].split('/')[0]
export const slugs = Object.keys(astroIndexes).map(slugOf)

const pick = (loaders: Loaders, ending: string) => Object.keys(loaders).find((path) => path.endsWith(ending))

export async function examplesOf(slug: string): Promise<{ twins: Twin[]; examples: [string, unknown][] }> {
  const preview = pick(previews, `/components/${slug === 'sidebar' ? 'sidebar-component' : slug}/preview.tsx`)
  const file = pick(own, `/examples/${slug}.tsx`)
  const extra = file ? await own[file]() : {}
  const first = preview && !('default' in extra) ? await previews[preview]() : {}

  const used = new Set([slug, ...adaptersIn([preview, file].filter((path) => path !== undefined), (path) => sources[path])])
  const twins = await Promise.all(
    [...used].map(async (name) => {
      const react = pick(reactIndexes, `/react-${name}/src/index.ts`) ?? pick(reactIndexes, `/react-${name}/src/index.tsx`)
      const astro = pick(astroIndexes, `/astro-${name}/src/index.ts`)
      return { slug: name, react: react ? await reactIndexes[react]() : undefined, astro: astro ? await astroIndexes[astro]() : {} }
    }),
  )
  return { twins, examples: [...Object.entries(first), ...Object.entries(extra)] }
}
