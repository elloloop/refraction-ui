import { asChannels, checkValue, isColor, isKnown, type Mode, type Tokens } from './tokens.js'
import type { Theme } from './file.js'
import { solid } from './values.js'

interface Block {
  selector: string
  mode?: Mode
  tokens: Tokens
}

/** The rules of a stylesheet that set custom properties, also inside layers and a query for the dark. */
function blocksOf(css: string, mode?: Mode): Block[] {
  const blocks: Block[] = []
  let start = 0
  for (let at = 0; at < css.length; at++) {
    if (css[at] === ';') start = at + 1
    if (css[at] !== '{') continue
    const head = css.slice(start, at).trim().replace(/\s+/g, ' ')
    let depth = 1
    let end = at + 1
    for (; end < css.length && depth > 0; end++) depth += css[end] === '{' ? 1 : css[end] === '}' ? -1 : 0
    const body = css.slice(at + 1, end - 1)
    const scheme = /^@media \(prefers-color-scheme: ?(light|dark)\)$/.exec(head)?.[1] as Mode | undefined
    if (/^@(layer|supports)\b/.test(head) || scheme) blocks.push(...blocksOf(body, scheme ?? mode))
    else if (!head.startsWith('@')) {
      const tokens = Object.fromEntries([...body.replace(/\{[^{}]*\}/g, '').matchAll(/--([\w-]+)\s*:\s*([^;{}]+)/g)].map(([, name, value]) => [name, value.trim().replace(/\s+/g, ' ')]))
      if (Object.keys(tokens).length) blocks.push({ selector: head, mode, tokens })
    }
    at = end - 1
    start = end
  }
  return blocks
}

const MARK = /\.([\w-]+)|\[data-[\w-]+=['"]?([\w-]+)['"]?\]/g

/** The theme and the mode that one selector is about, or `undefined` when it is about a part of a page. */
function aboutOf(selector: string): { name: string; mode?: Mode } | undefined {
  const marks = selector.replace(/:not\([^)]*\)/g, '')
  if (marks.replace(MARK, '').replace(/:root|\bhtml\b|\bbody\b|:host|\s/g, '')) return undefined
  let mode: Mode | undefined
  const names: string[] = []
  for (const [, byClass, byData] of marks.matchAll(MARK)) {
    const [, name, own] = /^(.*?)-?\b(light|dark)?$/.exec((byClass ?? byData).toLowerCase())!
    if (own) mode = own as Mode
    if (name) names.push(name.replace(/^theme-|-theme$/g, ''))
  }
  // `.dark .ocean` is a theme, and `.card .title` is not.
  if (names.length > 1 && /\S\s+\S/.test(marks.trim())) return undefined
  return { name: [...new Set(names)].join('-'), mode }
}

export interface Imported {
  themes: Record<string, Theme>
  /** What could not be taken over, and why. */
  left: { what: string; why: string }[]
}

const MAX_CHAIN = 8

/** Reads the themes out of the CSS of an app. `name` is that of the theme of the whole page. */
export function importThemes(css: string, name: string): Imported {
  const found = new Map<string, Record<Mode, Tokens> & { selectors: Record<Mode, Set<string>> }>()
  const left: Imported['left'] = []
  for (const { selector, mode, tokens } of blocksOf(css.replace(/\/\*[\s\S]*?\*\//g, ''))) {
    // Two selectors of one rule can be the same theme, such as `:root` and `.light`.
    const added = new Set<string>()
    for (const one of selector.split(/,(?![^(]*\))/).map((part) => part.trim())) {
      const about = aboutOf(one)
      if (!about) {
        left.push({ what: one, why: 'it is about a part of a page' })
        continue
      }
      const own = about.mode ?? mode ?? 'light'
      const theme = found.get(about.name) ?? { light: {}, dark: {}, selectors: { light: new Set(), dark: new Set() } }
      found.set(about.name, theme)
      if (about.mode || !mode) theme.selectors[own].add(one)
      if (!added.has(`${about.name} ${own}`)) Object.assign(theme[own], tokens)
      added.add(`${about.name} ${own}`)
    }
  }

  const page = found.get('') ?? { light: {}, dark: {} }
  const themes: Record<string, Theme> = {}
  for (const [key, theme] of [...found].sort(([a], [b]) => Number(b === '') - Number(a === ''))) {
    const own = { ...theme.light, ...theme.dark }
    if (!['background', 'primary'].some((token) => own[token] !== undefined)) {
      if (key) left.push({ what: key, why: 'it sets neither --background nor --primary' })
      continue
    }
    // Another theme lies over that of the page, as it does in a browser.
    const light = { ...page.light, ...theme.light }
    const dark = { ...page.light, ...page.dark, ...theme.light, ...theme.dark }
    const label = key || name
    const read = split(light, dark, label, left)
    themes[label] = {
      ...(key ? { selectors: selectors(theme.selectors) } : {}),
      ...read,
    }
  }
  return { themes, left: [...new Map(left.map((one) => [`${one.what} ${one.why}`, one])).values()] }
}

const selectors = (own: Record<Mode, Set<string>>) => Object.fromEntries(Object.entries(own).flatMap(([mode, all]) => (all.size ? [[mode, [...all].join(', ')]] : [])))

/** Sorts what a theme sets into tokens of the library and colours of the app's own. */
function split(light: Tokens, dark: Tokens, label: string, left: Imported['left']): Theme {
  const theme: Theme = { light: {}, dark: {} }
  const extra: Record<Mode, Tokens> = { light: {}, dark: {} }
  for (const [mode, tokens] of [['light', light], ['dark', dark]] as const) {
    for (const [name, written] of Object.entries(tokens)) {
      const known = isKnown(name)
      const skip = (why: string) => left.push({ what: `--${name} of ${label} in ${mode}`, why })
      const value = follow(written, tokens)
      if (value === undefined) {
        skip(`${written} leads to a variable that is not in this CSS`)
        continue
      }
      try {
        if (known) checkValue(name, value)
        else solid(value)
      } catch (error) {
        skip(known ? (error as Error).message : 'it is neither a token of Refraction nor a colour')
        continue
      }
      const kept = isColor(name) || !known ? asChannels(value) : value
      const target = known ? theme : extra
      // A colour is written in both, so that none is worked out anew. The rest only where it differs.
      if (mode === 'light' || (known && isColor(name)) || kept !== target.light[name]) target[mode][name] = kept
    }
  }
  for (const name of Object.keys(extra.dark)) {
    if (extra.light[name] !== undefined) continue
    left.push({ what: `--${name} of ${label}`, why: 'it has a value in the dark only' })
    delete extra.dark[name]
  }
  return Object.keys(extra.light).length ? { ...theme, extra } : theme
}

/** The value with every `var()` in it replaced by what it stands for. */
function follow(value: string, tokens: Tokens, depth = 0): string | undefined {
  const reference = /var\(\s*--([\w-]+)\s*(?:,\s*((?:[^()]|\([^()]*\))*))?\)/.exec(value)
  if (!reference) return value
  if (depth > MAX_CHAIN) return undefined
  const [whole, name, fallback] = reference
  const next = tokens[name] ?? fallback
  return next === undefined ? undefined : follow(value.replace(whole, next), tokens, depth + 1)
}
