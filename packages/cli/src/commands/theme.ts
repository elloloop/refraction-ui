import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname, relative, resolve } from 'node:path'
import { validateThemeContrast } from '@refraction-ui/tailwind-config'
import type { Context } from '../context.js'
import { CliError, type Result } from '../io.js'
import { count } from '../text.js'
import { cssText, GENERATED } from '../theme/css.js'
import { dartText, ownFonts } from '../theme/dart.js'
import { readThemeFile, webOnly, type ThemeFile } from '../theme/file.js'
import { importThemes } from '../theme/import.js'
import { COLORS, DEPTH, MODES, resolveTheme, SHAPE, type Tokens } from '../theme/tokens.js'

/** Where a theme file is looked for when none is named. */
export const THEME_FILE = 'refraction.theme.json'
/** More than these are counted and not listed. */
const SHOWN = 12

export interface BuildOptions {
  check?: boolean
  force?: boolean
  strict?: boolean
}

const inBoth = (name: string) => name in COLORS || name in SHAPE || name in DEPTH
const listed = (title: string, lines: string[]) =>
  lines.length ? [`${title}\n${lines.slice(0, SHOWN).map((line) => `  ${line}`).join('\n')}${lines.length > SHOWN ? `\n  and ${lines.length - SHOWN} more` : ''}`] : []

/** `refraction theme build [file]` */
export function buildTheme(context: Context, name: string | undefined, { check, force, strict }: BuildOptions): Result {
  const { cwd } = context.io
  const path = resolve(cwd, name ?? THEME_FILE)
  if (!existsSync(path)) throw new CliError(`There is no file ${name ?? THEME_FILE} here.`, 'Make one from your CSS with `refraction theme import <file.css>`, or give its path.')
  const show = (file: string) => relative(cwd, file) || file
  const { output, themes } = readThemeFile(readFileSync(path, 'utf8'), show(path))
  const resolved = Object.entries(themes).map(([label, theme]) => ({ name: label, theme, resolved: resolveTheme(theme) }))

  const files = Object.entries(output).map(([kind, target]) => {
    const file = resolve(dirname(path), target)
    const source = relative(dirname(file), path).split('\\').join('/')
    const text = (kind === 'css' ? cssText : dartText)(source, resolved)
    const before = existsSync(file) ? readFileSync(file, 'utf8') : undefined
    return { file, text, before, state: before === text ? 'current' : check ? 'out of date' : 'written' }
  })
  if (!check) {
    const foreign = files.filter(({ before }) => before && !before.slice(0, 200).includes(GENERATED))
    if (foreign.length && !force) {
      throw new CliError(`${foreign.map(({ file }) => show(file)).join(' and ')} was not written by this command.`, 'Give another path in "output", or add --force to replace it.')
    }
    for (const { file, text, state } of files) {
      if (state === 'current') continue
      mkdirSync(dirname(file), { recursive: true })
      writeFileSync(file, text)
    }
  }

  const dashed = (tokens: Tokens) => Object.fromEntries(Object.entries(tokens).map(([token, value]) => [`--${token}`, value]))
  const hard = resolved.flatMap(({ name: theme, resolved: { light, dark } }) =>
    validateThemeContrast({ light: dashed(light), dark: dashed(dark) })
      .filter(({ passes }) => !passes)
      .map(({ pair, ratio }) => ({ theme, pair, ratio })),
  )
  const web = output.dart ? [...new Set(Object.values(themes).flatMap((theme) => webOnly(theme, inBoth)))] : []
  const fonts = output.dart ? [...new Set(resolved.flatMap(({ resolved: { light } }) => ownFonts(light)))] : []
  const made = Object.fromEntries(resolved.map(({ name: theme, resolved: { made: names } }) => [theme, names]))
  const stale = files.some(({ state }) => state === 'out of date')
  return {
    data: { file: show(path), files: files.map(({ file, state }) => ({ path: show(file), state })), themes: Object.keys(themes), made, hardToRead: hard, webOnly: web, fonts },
    text: [
      files.map(({ file, state }) => `${state}  ${show(file)}`).join('\n'),
      ...listed('Hard to read: text needs a contrast of 4.5', hard.map(({ theme, pair, ratio }) => `${theme} ${pair} is ${ratio}`)),
      ...(web.length ? [`On the web only, as Flutter has no setting for it: ${web.slice(0, SHOWN).join(', ')}${web.length > SHOWN ? ` and ${web.length - SHOWN} more` : ''}`] : []),
      ...(fonts.length ? [`Flutter needs the files of ${fonts.join(', ')} in your pubspec.yaml, and the web an @font-face.`] : []),
      ...(stale ? [`Run \`refraction theme build${name ? ` ${name}` : ''}\` and commit what it writes.`] : []),
    ].join('\n\n'),
    exitCode: stale || (strict && hard.length) ? 1 : 0,
  }
}

export interface ImportOptions {
  output?: string
  name: string
  css?: string
  dart?: string
  force?: boolean
}

/** `refraction theme import <css...>` */
export function importTheme(context: Context, sheets: string[], { output = THEME_FILE, name, css = 'theme.css', dart, force }: ImportOptions): Result {
  const { cwd } = context.io
  const missing = sheets.filter((sheet) => !existsSync(resolve(cwd, sheet)))
  if (missing.length) throw new CliError(`There is no file ${missing.join(' and ')} here.`)
  const path = resolve(cwd, output)
  if (existsSync(path) && !force) throw new CliError(`${output} is there already.`, 'Name another with -o, or add --force to replace it.')
  const { themes, left } = importThemes(sheets.map((sheet) => readFileSync(resolve(cwd, sheet), 'utf8')).join('\n'), name)
  if (!Object.keys(themes).length) throw new CliError('There is no theme in this CSS: nothing sets --background or --primary for a whole page.')
  const file: ThemeFile = { output: { css, ...(dart ? { dart } : {}) }, themes }
  const text = `${JSON.stringify(file, null, 2)}\n`
  // A name or an own colour that the file may not have is said now, and not at the first build.
  readThemeFile(text, output)
  mkdirSync(dirname(path), { recursive: true })
  writeFileSync(path, text)
  const sizes = Object.entries(themes).map(([label, theme]) => ({ name: label, ...Object.fromEntries(MODES.map((mode) => [mode, Object.keys(theme[mode]).length])), extra: Object.keys(theme.extra?.light ?? {}).length }))
  return {
    data: { file: output, themes: sizes, left },
    text: [
      `written  ${output}\n${Object.entries(themes).map(([label, { light, extra }]) => `  ${label}: ${count(Object.keys(light).length, 'token')}${extra ? ` and ${count(Object.keys(extra.light).length, 'colour')} of your own` : ''}`).join('\n')}`,
      ...listed('Left out', left.map(({ what, why }) => `${what}: ${why}`)),
      `Next: \`refraction theme build${output === THEME_FILE ? '' : ` ${output}`}\`.`,
    ].join('\n\n'),
  }
}
