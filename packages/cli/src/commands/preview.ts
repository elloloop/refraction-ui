import { existsSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { pathToFileURL } from 'node:url'
import { CliError, type Result } from '../io.js'
import type { Context } from '../context.js'
import { CATALOG_FILE, readCatalog } from '../catalog/load.js'
import { findPart } from '../catalog/search.js'
import type { Catalog, Component, Example } from '../catalog/types.js'
import { withPage } from '../browser/page.js'
import { REACT } from '../project/packages.js'
import { findProjects, packageRoot } from '../project/project.js'
import { readStyles } from '../project/styles.js'
import { requireComponent } from './catalog.js'
import { readTheme, readView, saveShot, type ViewOptions } from './browse.js'

export interface PreviewOptions extends ViewOptions {
  example?: string
  props?: string
  text?: string
  output?: string
  click?: string[]
  /** `false` draws with Refraction's own theme instead of this project's. */
  projectTheme?: boolean
}

/** What the page in preview/ is asked to draw. */
export type Drawing =
  | { kind: 'examples'; id: string; examples: Pick<Example, 'title' | 'component' | 'props'>[] }
  | { kind: 'component'; name: string; props: Record<string, unknown>; text?: string }

const PREVIEW_WIDTH = '800x600'

/** `refraction preview <component>` */
export async function preview(context: Context, name: string, options: PreviewOptions): Promise<Result> {
  const assets = join(context.assetsDir, 'preview')
  if (readCatalog(join(context.assetsDir, CATALOG_FILE))?.framework === 'flutter') {
    throw new CliError('A Flutter widget cannot be drawn by this command yet.', 'Run your app for the web and take a picture of it with `refraction screen <url>`.')
  }
  if (!existsSync(assets)) {
    throw new CliError('Only the React package can draw components.', `Run \`npx -p ${REACT} refraction preview ${name}\`, or \`refraction screen <url>\` for your own app.`)
  }
  // The pictures are of this CLI's own version, so its own catalogue describes them.
  const catalog = readCatalog(join(context.assetsDir, CATALOG_FILE))!
  const component = requireComponent(catalog, name)
  const drawing = toDrawing(catalog, component, name, options)
  const theme = readTheme(options.theme)
  const styles = options.projectTheme === false ? '' : projectTokens(context)
  const view = readView({ size: PREVIEW_WIDTH, ...options })

  const folder = mkdtempSync(join(tmpdir(), 'refraction-preview-'))
  try {
    const file = join(folder, 'index.html')
    writeFileSync(file, previewPage(assets, drawing, styles, theme))
    const { shot, errors } = await withPage(context.io, view, async (page) => {
      await page.open(pathToFileURL(file).href)
      for (const target of options.click ?? []) await page.click(target)
      // Something opened on top of the page is outside the part that is cropped to.
      const crop = options.click?.length ? { fullPage: true } : { fit: '#refraction-preview' }
      return { shot: await page.screenshot(crop), errors: page.errors }
    })
    const path = saveShot(context, shot, options.output, `${component.id}.png`)
    const examples = component.examples.map(({ id, title }) => ({ id, title }))
    const data = { component: component.id, version: catalog.version, theme, projectTheme: styles !== '', path, width: shot.width, height: shot.height, examples, errors }
    const lines = [`${path} (${shot.width}x${shot.height}, ${theme}, ${styles ? "this project's theme" : "Refraction's theme"})`]
    if (errors.length) lines.push(`It did not draw cleanly:\n${errors.map((error) => `  ${error}`).join('\n')}`)
    return { data, text: lines.join('\n'), exitCode: errors.length ? 1 : 0 }
  } finally {
    rmSync(folder, { recursive: true, force: true })
  }
}

function toDrawing(catalog: Catalog, component: Component, name: string, { example, props, text }: PreviewOptions): Drawing {
  if (props !== undefined || text !== undefined) {
    if (example) throw new CliError('--example cannot be used with --props or --text.')
    const part = findPart(catalog, name) ?? { part: component.parts[0] }
    return { kind: 'component', name: part.part.name, props: readProps(props), ...(text === undefined ? {} : { text }) }
  }
  const { id, examples } = component
  if (!examples.length) throw new CliError(`${component.title} has no examples.`, `Draw it with --props, for example \`refraction preview ${component.parts[0].name} --props '{}'\`.`)
  const chosen = example ? examples.filter((candidate) => candidate.id === example) : examples
  if (!chosen.length) throw new CliError(`${component.title} has no example called ${example}.`, `The examples are ${examples.map((candidate) => candidate.id).join(', ')}.`)
  return { kind: 'examples', id, examples: chosen }
}

function readProps(json = '{}'): Record<string, unknown> {
  let props: unknown
  try {
    props = JSON.parse(json)
  } catch (error) {
    throw new CliError(`--props is not JSON: ${(error as Error).message}.`, `Write it as --props '{"variant":"outline"}'.`)
  }
  if (typeof props === 'object' && props !== null && !Array.isArray(props)) return props as Record<string, unknown>
  throw new CliError('--props has to be an object.', `Write it as --props '{"variant":"outline"}'.`)
}

const RULE = /([^{};]+)\{([^{}]*)\}/g
const CUSTOM_PROPERTY = /--[\w-]+\s*:[^;]+/g

/** The token values this project sets, as plain CSS a browser reads without Tailwind. */
export function projectTokens({ io }: Context): string {
  if (!packageRoot(io.cwd)) return ''
  const projects = findProjects(io.cwd)
  if (projects.length !== 1 || !projects[0].library) return ''
  return readStyles(projects[0])
    .sheets.flatMap(({ text }) =>
      [...text.replace(/\/\*[\s\S]*?\*\//g, '').matchAll(RULE)].flatMap(([, selector, body]) => {
        const tokens = body.match(CUSTOM_PROPERTY)
        // `@theme` and other at-rules are instructions to Tailwind.
        return tokens && !selector.includes('@') ? [`${selector.trim()} { ${tokens.map((token) => token.trim()).join('; ')} }`] : []
      }),
    )
    .join('\n')
}

function previewPage(assets: string, drawing: Drawing, styles: string, theme: string): string {
  const asset = (file: string) => pathToFileURL(join(assets, file)).href
  // `<` would end the script early if a prop held "</script>".
  const data = JSON.stringify(drawing).replace(/</g, '\\u003c')
  return `<!doctype html>
<html lang="en" class="${theme}" data-theme="${theme}">
<meta charset="utf-8">
<link rel="stylesheet" href="${asset('preview.css')}">
<style>${styles.replace(/<\//g, '<\\/')}</style>
<body><div id="refraction-preview"></div>
<script src="${asset('preview.js')}"></script>
<script>RefractionPreview.draw(${data})</script>
`
}
