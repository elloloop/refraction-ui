import { existsSync, readFileSync, readdirSync, watch, writeFileSync } from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const site = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const folder = path.join(site, 'src/app/components')
const target = path.join(folder, 'previews.generated.ts')

const foldersWith = (file) =>
  readdirSync(folder, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && existsSync(path.join(folder, entry.name, file)))
    .map((entry) => entry.name)
    .sort()

/** The catalogue names every component that has a page, and no other. */
function checkCatalog() {
  const catalog = JSON.parse(readFileSync(path.join(folder, 'catalog.json'), 'utf8'))
  const listed = catalog.flatMap((category) => category.components.map((component) => component.slug))
  const pages = foldersWith('page.tsx')
  const problems = [
    ...pages.filter((slug) => !listed.includes(slug)).map((slug) => `${slug} has a page and no entry`),
    ...listed.filter((slug) => !pages.includes(slug)).map((slug) => `${slug} has an entry and no page`),
    ...listed.filter((slug, i) => listed.indexOf(slug) !== i).map((slug) => `${slug} has two entries`),
  ]
  if (problems.length) {
    throw new Error(`src/app/components/catalog.json does not match the pages:\n  ${problems.join('\n  ')}`)
  }
}

/**
 * Writes the list of every `<component>/preview.tsx`, each loaded on its own
 * when its tile comes near the screen. next.config.ts calls this, so a new
 * preview needs nothing but its file.
 */
export function writePreviewMap() {
  checkCatalog()
  const lines = foldersWith('preview.tsx').map((slug) => `  '${slug}': () => import('./${slug}/preview'),`)
  const source = `// Written by scripts/preview-map.mjs. Do not edit.
import type { ComponentType } from 'react'

export const previews: Record<string, () => Promise<{ default: ComponentType }>> = {
${lines.join('\n')}
}
`
  if (!existsSync(target) || readFileSync(target, 'utf8') !== source) writeFileSync(target, source)
}

/** Keeps the list right while the site runs in development. */
export function watchPreviewMap() {
  let timer
  watch(folder, { recursive: true }, (_event, file) => {
    if (!file || !/(^|\/)(preview|page)\.tsx$|^catalog\.json$/.test(file)) return
    clearTimeout(timer)
    timer = setTimeout(() => {
      try {
        writePreviewMap()
      } catch (error) {
        console.error(error.message)
      }
    }, 200)
  }).unref()
}

// By hand: node scripts/preview-map.mjs
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) writePreviewMap()
