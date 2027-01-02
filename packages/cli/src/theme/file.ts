import { CliError } from '../io.js'
import { isKnown, checkValue, MODES, type Mode, type Tokens } from './tokens.js'
import { solid } from './values.js'

/** One theme as it is written down. What it leaves out is worked out. */
export interface Theme {
  /** Where its CSS applies. The first theme is the page's own, and another one is a class by default. */
  selectors?: Partial<Record<Mode, string>>
  light: Tokens
  /** What is different in the dark. */
  dark: Tokens
  /** Colours that are the app's own, such as those of its calendar, for both sides too. */
  extra?: Record<Mode, Tokens>
}

/** The file that the CSS and the Dart are written from. */
export interface ThemeFile {
  output: { css?: string; dart?: string }
  themes: Record<string, Theme>
}

const NAME = /^[a-z][a-z0-9]*(-[a-z0-9]+)*$/
const KEYS = { file: ['output', 'themes'], output: ['css', 'dart'], theme: ['selectors', 'light', 'dark', 'extra'], modes: MODES as string[] }

/** Reads and checks a theme file. Every mistake is named, so that they can be corrected at once. */
export function readThemeFile(text: string, path: string): ThemeFile {
  let json: unknown
  try {
    json = JSON.parse(text)
  } catch (error) {
    throw new CliError(`${path} is not JSON: ${(error as Error).message}`)
  }
  const mistakes: string[] = []
  const object = (value: unknown, where: string, keys?: string[]): Record<string, unknown> => {
    if (value === undefined) return {}
    if (typeof value !== 'object' || value === null || Array.isArray(value)) {
      mistakes.push(`${where} has to be an object`)
      return {}
    }
    for (const key of Object.keys(value)) if (keys && !keys.includes(key)) mistakes.push(`${where} has no "${key}"; it can have ${keys.join(', ')}`)
    return value as Record<string, unknown>
  }
  const strings = (value: unknown, where: string, keys?: string[]): Tokens =>
    Object.fromEntries(
      Object.entries(object(value, where, keys)).filter((entry): entry is [string, string] => {
        if (typeof entry[1] === 'string') return true
        mistakes.push(`${where}.${entry[0]} has to be text in quotes`)
        return false
      }),
    )
  const tokens = (value: unknown, where: string): Tokens => {
    const read = strings(value, where)
    for (const [name, content] of Object.entries(read)) {
      if (!isKnown(name)) mistakes.push(`${where}.${name} is not a token of Refraction; a colour of your own goes into "extra"`)
      else attempt(() => checkValue(name, content), `${where}.${name}`)
    }
    return read
  }
  const extras = (value: unknown, where: string): Tokens => {
    const read = strings(value, where)
    for (const [name, content] of Object.entries(read)) {
      if (!NAME.test(name)) mistakes.push(`${where}.${name} has to be in small letters, with dashes between words`)
      else if (isKnown(name)) mistakes.push(`${where}.${name} is a token of Refraction and goes into "${where.split('.').at(-1)}"`)
      else attempt(() => solid(content), `${where}.${name}`)
    }
    return read
  }
  const attempt = (check: () => void, where: string) => {
    try {
      check()
    } catch (error) {
      mistakes.push(`${where}: ${(error as Error).message}`)
    }
  }

  const file = object(json, 'the file', KEYS.file)
  const output = strings(file.output, 'output', KEYS.output)
  if (!output.css && !output.dart) mistakes.push('output needs a "css" or a "dart" path')
  // Analyzers and `refraction check` skip files of this name, which are full of fixed colours.
  if (output.dart && !output.dart.endsWith('.g.dart')) mistakes.push('output.dart has to end in .g.dart')
  const themes: Record<string, Theme> = {}
  for (const [name, value] of Object.entries(object(file.themes, 'themes'))) {
    if (!NAME.test(name)) mistakes.push(`the theme "${name}" has to be in small letters, with dashes between words`)
    const theme = object(value, name, KEYS.theme)
    const extra = theme.extra === undefined ? undefined : object(theme.extra, `${name}.extra`, KEYS.modes)
    themes[name] = {
      ...(theme.selectors === undefined ? {} : { selectors: strings(theme.selectors, `${name}.selectors`, KEYS.modes) }),
      light: tokens(theme.light, `${name}.light`),
      dark: tokens(theme.dark, `${name}.dark`),
      ...(extra ? { extra: { light: extras(extra.light, `${name}.extra.light`), dark: extras(extra.dark, `${name}.extra.dark`) } } : {}),
    }
  }
  const names = Object.keys(themes)
  if (!names.length) mistakes.push('themes needs at least one theme')
  const own = (name: string) => Object.keys(themes[name].extra?.light ?? {}).sort()
  for (const name of names) {
    // One Dart class holds them, and one class name reads them, so each theme needs a value for each.
    if (own(name).join() !== own(names[0]).join()) mistakes.push(`${name}.extra.light has to have the same names as ${names[0]}.extra.light`)
    for (const key of Object.keys(themes[name].extra?.dark ?? {})) if (!own(name).includes(key)) mistakes.push(`${name}.extra.dark.${key} is not in ${name}.extra.light`)
  }
  if (mistakes.length) throw new CliError(`${path} has ${mistakes.length === 1 ? 'a mistake' : `${mistakes.length} mistakes`}:\n${mistakes.map((mistake) => `  - ${mistake}`).join('\n')}`)
  return { output, themes }
}

/** The app's own colours in `mode`. */
export const extraOf = ({ extra }: Theme, mode: Mode): Tokens => ({ ...extra?.light, ...(mode === 'dark' ? extra?.dark : {}) })

/** What a theme says that reaches the web alone. */
export const webOnly = ({ light, dark }: Theme, both: (name: string) => boolean) => [...new Set([...Object.keys(light), ...Object.keys(dark)])].filter((name) => !both(name))

