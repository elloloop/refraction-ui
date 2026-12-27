import { mkdirSync, mkdtempSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join, resolve } from 'node:path'
import { CliError, type Result } from '../io.js'
import type { Context } from '../context.js'
import { withPage, type Page, type Shot, type View } from '../browser/page.js'
import { flatten, printNode, printTree, type LayoutNode } from '../browser/tree.js'

const DEVICES = {
  desktop: { width: 1280, height: 800, scale: 1, mobile: false },
  tablet: { width: 820, height: 1180, scale: 1, mobile: true },
  phone: { width: 390, height: 844, scale: 2, mobile: true },
} as const

export interface ViewOptions {
  device?: string
  size?: string
  scale?: number
  theme?: string
}

export interface PageOptions extends ViewOptions {
  wait?: string
  click?: string[]
}

export interface ScreenOptions extends PageOptions {
  output?: string
  fullPage?: boolean
  annotate?: boolean
}

export interface LayoutOptions extends PageOptions {
  flat?: boolean
  full?: boolean
}

export type Theme = 'light' | 'dark'

export function readTheme(theme = 'light'): Theme {
  if (theme === 'light' || theme === 'dark') return theme
  throw new CliError(`There is no theme called ${theme}.`, 'The themes are light and dark.')
}

export function readView({ device = 'desktop', size, scale, theme }: ViewOptions): View {
  if (!Object.hasOwn(DEVICES, device)) throw new CliError(`There is no device called ${device}.`, `The devices are ${Object.keys(DEVICES).join(', ')}.`)
  const preset = DEVICES[device as keyof typeof DEVICES]
  const numbers = size === undefined ? undefined : /^([1-9]\d{1,4})x([1-9]\d{1,4})$/.exec(size)
  if (numbers === null) throw new CliError(`${size} is not a size.`, 'Write it as 1280x800.')
  return {
    ...preset,
    ...(numbers ? { width: Number(numbers[1]), height: Number(numbers[2]) } : {}),
    ...(scale ? { scale } : {}),
    dark: readTheme(theme) === 'dark',
  }
}

/** `localhost:3000` is what people type; a browser needs the scheme. */
export function readUrl(address: string): string {
  const url = /^(https?|file):\/\//.test(address) ? address : `http://${address}`
  if (URL.canParse(url)) return url
  throw new CliError(`${address} is not an address.`, 'Write it as http://localhost:3000/settings.')
}

/** Opens the page and does what the options ask for before it is looked at. */
export async function arrive(page: Page, url: string, { wait, click = [] }: PageOptions): Promise<void> {
  await page.open(url)
  if (wait) await page.waitFor(wait)
  for (const name of click) await page.click(name)
}

/** Writes a picture where it was asked for, or in a new temporary folder. */
export function saveShot({ io }: Context, shot: Shot, output: string | undefined, name: string): string {
  const path = output ? resolve(io.cwd, output) : join(mkdtempSync(join(tmpdir(), 'refraction-')), name)
  mkdirSync(dirname(path), { recursive: true })
  writeFileSync(path, shot.png)
  return path
}

function errorLines(errors: string[]): string[] {
  return errors.length ? [`The page reported ${errors.length === 1 ? 'an error' : `${errors.length} errors`}:\n${errors.map((error) => `  ${error}`).join('\n')}`] : []
}

/** `refraction screen <url>` */
export async function screen(context: Context, address: string, options: ScreenOptions): Promise<Result> {
  const url = readUrl(address)
  const { shot, marks, errors } = await withPage(context.io, readView(options), async (page) => {
    await arrive(page, url, options)
    const marks = options.annotate ? await page.annotate() : []
    return { shot: await page.screenshot({ fullPage: options.fullPage }), marks, errors: page.errors }
  })
  const path = saveShot(context, shot, options.output, 'screen.png')
  return {
    data: { url, path, width: shot.width, height: shot.height, marks: marks.map((node, index) => ({ mark: index + 1, ...node })), errors },
    text: [`${path} (${shot.width}x${shot.height})`, ...(marks.length ? [marks.map((node, index) => `  ${index + 1}  ${printNode(node)}`).join('\n')] : []), ...errorLines(errors)].join('\n\n'),
  }
}

/** `refraction layout <url>` */
export async function layout(context: Context, address: string, options: LayoutOptions): Promise<Result> {
  const url = readUrl(address)
  const { tree, errors } = await withPage(context.io, readView(options), async (page) => {
    await arrive(page, url, options)
    return { tree: await page.layout({ full: options.full }), errors: page.errors }
  })
  const nodes: LayoutNode[] = options.flat ? flatten(tree) : tree
  return { data: { url, nodes, errors }, text: [printTree(nodes), ...errorLines(errors)].join('\n\n') }
}
