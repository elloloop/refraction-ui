import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import type { Context } from '../context.js'
import { CliError } from '../io.js'
import { loadCatalog } from '../catalog/load.js'
import { interfaceFiles } from '../commands/check.js'
import type { Project } from '../project/project.js'
import { declaredSource, findPubInstalled, FLUTTER, pubAddCommand, readPubspec } from '../project/pub.js'
import { scanDart } from '../source/dart.js'
import { checkImports, checkLatest, type Check, type DoctorOptions } from './checks.js'

/** The widget that hands the theme to every Refraction widget below it. */
const THEME = 'RefractionTheme'
/** Gives the app the light or the dark theme, by the person's choice or their device's. */
const PROVIDER = 'RefractionThemeProvider'
/** What starts a Flutter app, and so marks the package that has to provide the theme. */
const START = 'runApp'
export const WRAP_APP = `runApp(${PROVIDER}(light: RefractionThemeData.light(), dark: RefractionThemeData.dark(), child: const MyApp()))`

/** Everything doctor looks at in one Dart package, in the order a person would fix it. */
export async function checkFlutterProject(context: Context, project: Project, options: DoctorOptions): Promise<Check[]> {
  if (!project.library) {
    return [{ name: 'library', status: 'fail', message: 'Refraction is not a dependency of this package.', fix: pubAddCommand([FLUTTER]) }]
  }
  const installed = findPubInstalled(project.dir, project.library)
  if (!installed) {
    return [{ name: 'library', status: 'fail', message: `${project.library} is declared but not installed.`, fix: 'flutter pub get' }]
  }
  const source = declaredSource(readPubspec(project.dir)!, project.library)!
  const from = /^(path|git)\b/.test(source) ? `, from ${source}` : ''
  const checks: Check[] = [{ name: 'library', status: 'ok', message: `${installed.name} ${installed.version} is installed${from}.` }]
  let loaded
  try {
    loaded = loadCatalog(context, project.dir)
  } catch (error) {
    if (!(error instanceof CliError)) throw error
    // Without a catalogue nothing here can say which names that version has.
    return [...checks, { name: 'catalogue', status: 'warn', message: error.message, fix: error.hint }, checkTheme(project)]
  }
  return [
    ...checks,
    ...(loaded.note ? [{ name: 'catalogue', status: 'info', message: loaded.note, fix: 'refraction update' } as const] : []),
    ...(options.offline ? [] : [await checkLatest(context, installed)]),
    checkTheme(project),
    checkImports(project, loaded.catalog),
  ]
}

export type ThemeState = 'present' | 'missing' | 'no-app'

/** Whether the package wraps its app in the theme. One that starts no app leaves that to the app. */
export function themeState(project: Project): ThemeState {
  let startsApp = false
  for (const file of interfaceFiles(project)) {
    const source = readFileSync(join(project.dir, file), 'utf8')
    if (!source.includes(THEME) && !source.includes(START)) continue
    const scan = scanDart(source)
    if (scan.calls.some((call) => call.name === THEME || call.name === PROVIDER)) return 'present'
    startsApp ||= scan.names.has(START)
  }
  return startsApp ? 'missing' : 'no-app'
}

function checkTheme(project: Project): Check {
  const state = themeState(project)
  if (state === 'present') return { name: 'theme', status: 'ok', message: `The app is wrapped in ${THEME}.` }
  if (state === 'no-app') return { name: 'theme', status: 'info', message: `This package starts no app, so the app that uses it has to wrap itself in ${THEME}.` }
  return { name: 'theme', status: 'fail', message: `Nothing here makes a ${THEME}, and every Refraction widget looks for one above it.`, fix: `Wrap the app where it starts: ${WRAP_APP}` }
}
