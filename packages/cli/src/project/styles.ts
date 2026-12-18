import { existsSync, readFileSync, statSync } from 'node:fs'
import { createRequire } from 'node:module'
import { dirname, join, resolve } from 'node:path'
import { findInstalled } from './packages.js'
import type { Project } from './project.js'
import { ASTRO_FILE, SCRIPT_FILE } from '../source/scan.js'

export interface TextFile {
  path: string
  text: string
}

export interface Styles {
  /** The project's stylesheets and every stylesheet they import. */
  sheets: TextFile[]
  /** The Tailwind config files that apply, then the presets they import. */
  configs: TextFile[]
  /** A config imports something that could not be found, so what it sets is not known. */
  incomplete: boolean
}

const SHEET = /\.(css|scss|pcss)$/
const CONFIG = /(^|\/)tailwind\.config\.(js|cjs|mjs|ts|cts|mts)$/
const SCRIPT_IMPORT = /(?:import|require\()\s*['"]([^'"]+\.css)['"]/g
const SHEET_IMPORT = /@import\s+(?:url\()?['"]([^'"]+)['"]/g
const CONFIG_IMPORT = /@config\s+['"]([^'"]+)['"]/g
const MODULE_IMPORT = /(?:require\(|from|import)\s*['"]([^'"]+)['"]/g
/** Tailwind itself, its plugins and Node say nothing about the project's theme. */
const NOT_A_PRESET = /^(tailwindcss|@tailwindcss\/|node:|path$|fs$|url$|module$)|^@refraction-ui\//
const STYLE_BLOCK = /<style\b[^>]*>([\s\S]*?)<\/style>/g

/** Follows a project's stylesheets into the packages they come from. */
export function readStyles(project: Project): Styles {
  const sheets = new Map<string, TextFile>()
  const configs = new Map<string, TextFile>()
  let incomplete = false
  const addConfig = (path: string) => {
    if (configs.has(path) || !existsSync(path)) return
    const text = withoutComments(readFileSync(path, 'utf8'))
    configs.set(path, { path, text })
    for (const [, spec] of text.matchAll(MODULE_IMPORT)) {
      if (NOT_A_PRESET.test(spec)) continue
      const module = resolveModule(path, spec)
      if (module) addConfig(module)
      else incomplete = true
    }
  }
  const addText = (path: string, text: string) => {
    sheets.set(path, { path, text })
    for (const [, spec] of text.matchAll(SHEET_IMPORT)) follow(dirname(path), spec)
    for (const [, spec] of text.matchAll(CONFIG_IMPORT)) addConfig(resolve(dirname(path), spec))
  }
  const follow = (from: string, spec: string) => {
    const path = resolveSheet(from, spec)
    if (path && !sheets.has(path)) addText(path, readFileSync(path, 'utf8'))
  }

  for (const file of project.files) {
    const path = join(project.dir, file)
    if (SHEET.test(file)) follow(project.dir, path)
    else if (CONFIG.test(file)) addConfig(path)
    else if (SCRIPT_FILE.test(file) || ASTRO_FILE.test(file)) {
      const text = readFileSync(path, 'utf8')
      for (const [, spec] of text.matchAll(SCRIPT_IMPORT)) follow(dirname(path), spec)
      if (ASTRO_FILE.test(file)) for (const [, css] of text.matchAll(STYLE_BLOCK)) addText(path, css)
    }
  }
  return { sheets: [...sheets.values()], configs: [...configs.values()], incomplete }
}

/** The file an import means, or `undefined` for one that is not a file here. */
function resolveSheet(from: string, spec: string): string | undefined {
  if (spec.startsWith('.') || spec.startsWith('/')) {
    const path = resolve(from, spec)
    return [path, `${path}.css`].find((candidate) => SHEET.test(candidate) && existsSync(candidate))
  }
  if (!SHEET.test(spec)) return undefined
  try {
    return createRequire(join(from, 'sheet.js')).resolve(spec)
  } catch {
    // Not exported for `require`, as a stylesheet may not be. Look at the file itself.
    const parts = spec.split('/')
    const name = parts.splice(0, spec.startsWith('@') ? 2 : 1).join('/')
    const installed = findInstalled(from, name)
    const path = installed && join(installed.dir, ...parts)
    return path && existsSync(path) ? path : undefined
  }
}

/** Every custom property the stylesheets give a value. */
const DECLARATION = /(--[\w-]+)\s*:\s*([^;{}]+)/g
const REFERENCE = /^var\(\s*(--[\w-]+)\s*(?:,[\s\S]*)?\)$/
const FULL_COLOR = /^(#[0-9a-f]{3,8}$|(rgb|hsl|hwb|lab|lch|oklab|oklch|color|color-mix)a?\(|(white|black|transparent|currentcolor)$)/i
/** Longer chains than this are a loop. */
const MAX_CHAIN = 8

/** Every value each custom property is given, in any theme or mode. */
export function tokenValues({ sheets }: Styles): Map<string, string[]> {
  const values = new Map<string, string[]>()
  for (const { text } of sheets) {
    for (const [, name, value] of text.replace(/\/\*[\s\S]*?\*\//g, '').matchAll(DECLARATION)) {
      values.set(name, [...(values.get(name) ?? []), value.trim().replace(/\s+/g, ' ')])
    }
  }
  return values
}

export function definedTokens(styles: Styles): Set<string> {
  return new Set(tokenValues(styles).keys())
}

/**
 * The colour a token holds when it holds a whole one, such as `#fff` or `rgb(0 0 0)`, also
 * through other variables. Refraction reads a token as `hsl(var(--name))`, which needs the
 * three HSL numbers and cannot read a whole colour.
 */
export function fullColorOf(values: Map<string, string[]>, name: string, depth = 0): string | undefined {
  for (const value of values.get(name) ?? []) {
    if (FULL_COLOR.test(value)) return value
    const next = REFERENCE.exec(value)?.[1]
    const found = next && depth < MAX_CHAIN ? fullColorOf(values, next, depth + 1) : undefined
    if (found) return found
  }
  return undefined
}

/** Whether Tailwind reads the library's files, so the classes they use exist. */
export function scansLibrary({ sheets, configs }: Styles, library: string): boolean {
  const named = sheets.some(({ text }) => [...text.matchAll(/@source\s+['"]([^'"]+)['"]/g)].some(([, path]) => path.includes(library)))
  return named || configs.some(({ text }) => text.includes(library))
}

/** Where Tailwind's utilities for the theme, such as `bg-primary`, come from. */
export type ColorSource = 'preset' | 'own' | 'unknown' | 'none'

export function colorSource({ sheets, configs, incomplete }: Styles): ColorSource {
  if (configs.some(({ text }) => text.includes('refractionPreset'))) return 'preset'
  const own = configs.some(({ text }) => /\bprimary['"]?\s*[:,]/.test(text)) || sheets.some(({ text }) => text.includes('--color-primary'))
  if (own) return 'own'
  return incomplete ? 'unknown' : 'none'
}

/** Tailwind 4 draws a border in the text's colour unless a base style says otherwise. */
export function setsBorderColor({ sheets }: Styles): boolean {
  return sheets.some(({ text }) => /border-color\s*:|@apply[^;]*\bborder-border\b|--default-border-color/.test(text))
}

function resolveModule(from: string, spec: string): string | undefined {
  if (!spec.startsWith('.')) {
    try {
      return createRequire(from).resolve(spec)
    } catch {
      return undefined
    }
  }
  const path = resolve(dirname(from), spec)
  const candidates = ['', '.js', '.ts', '.cjs', '.mjs', '/index.js', '/index.ts'].map((end) => path + end)
  return candidates.find((candidate) => statSync(candidate, { throwIfNoEntry: false })?.isFile())
}

/** A commented-out preset is not a preset. Leaves `//` inside a path or an address alone. */
function withoutComments(text: string): string {
  return text.replace(/(^|[\s,;{}()[\]])\/\*[\s\S]*?\*\//g, '$1').replace(/(^|\s)\/\/.*$/gm, '$1')
}
