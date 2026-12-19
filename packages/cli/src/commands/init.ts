import { writeFileSync } from 'node:fs'
import { dirname, join, relative } from 'node:path'
import { CliError, type Result } from '../io.js'
import type { Context } from '../context.js'
import { findInstalled, installCommand, packageManagerOf, TAILWIND_CONFIG } from '../project/packages.js'
import { findProjects, type Project } from '../project/project.js'
import { colorSource, definedTokens, readStyles, scansLibrary, setsBorderColor, type TextFile } from '../project/styles.js'
import { addSkills, agentsHere, skillNames } from '../skills/skills.js'
import { loadCatalog } from '../catalog/load.js'
import { themeState, WRAP_APP } from '../doctor/flutter.js'
import { findPubInstalled, FLUTTER, pubAddCommand } from '../project/pub.js'

const TAILWIND_IMPORT = /^[ \t]*@import\s+['"]tailwindcss['"][^;]*;[ \t]*\n?/m
const TAILWIND_LAYERS = /^[ \t]*@tailwind\s+base\s*;/m
const BORDERS = `
@layer base {
  *,
  ::before,
  ::after {
    border-color: hsl(var(--border));
  }
}
`
const CONFIG_NAME = 'tailwind.config.mjs'

/** `refraction init` makes the edits doctor asks for, and only the ones that are missing. */
export function init(context: Context, options: { skills?: boolean }): Result {
  const { io } = context
  const projects = findProjects(io.cwd)
  if (projects.length > 1) throw new CliError('Several packages here use Refraction.', 'Run this inside the one to set up.')
  const [project] = projects
  const done: string[] = []
  const todo: string[] = []
  const show = (path: string) => relative(io.cwd, path)

  if (project.kind === 'pub') {
    todo.push(...flutterSteps(project))
  } else {
    const library = project.library ?? loadCatalog(context).catalog.package
    const missing = [library, 'tailwindcss', TAILWIND_CONFIG].filter((name) => !findInstalled(project.dir, name))
    if (missing.length) todo.push(`Install what is missing, then run this again:\n      ${installCommand(packageManagerOf(io.cwd), missing)}`)
    else setUpStyles(project, library, done, todo, show)
  }

  if (options.skills !== false) {
    for (const { path, change } of addSkills(context, skillNames(context), agentsHere(context), false)) {
      if (change === 'added' || change === 'updated') done.push(`${change} ${show(path)}`)
    }
  }
  const text = [
    done.length ? `Done\n${done.map((line) => `  ✓ ${line}`).join('\n')}` : '',
    todo.length ? `Left for you\n${todo.map((line) => `  - ${line}`).join('\n')}` : done.length ? 'Check it with `refraction doctor`.' : 'Nothing to do: this project is set up.',
  ]
  return { data: { done, todo }, text: text.filter(Boolean).join('\n\n'), exitCode: todo.length ? 1 : 0 }
}

/** A Dart package is set up by its own tools and in its own code, so what is missing is left to the person. */
function flutterSteps(project: Project): string[] {
  if (!project.library) return [`Add the library, then run this again:\n      ${pubAddCommand([FLUTTER])}`]
  if (!findPubInstalled(project.dir, project.library)) return ['Get the packages, then run this again:\n      flutter pub get']
  return themeState(project) === 'missing' ? [`Wrap the app in the theme, where it starts:\n      ${WRAP_APP}`] : []
}

function setUpStyles(project: Project, library: string, done: string[], todo: string[], show: (path: string) => string): void {
  const styles = readStyles(project)
  const main = styles.sheets.find(({ path, text }) => path.startsWith(project.dir) && (TAILWIND_IMPORT.test(text) || TAILWIND_LAYERS.test(text)))
  if (!main) {
    todo.push('Add a stylesheet that has `@import "tailwindcss";`, import it from your app, then run this again.')
    return
  }
  const lines: string[] = []
  if (!definedTokens(styles).has('--primary')) lines.push(`@import '${library}/styles.css';`)

  const needsConfig = !scansLibrary(styles, library) || colorSource(styles) === 'none'
  const config = styles.configs[0]
  if (needsConfig && config) {
    todo.push(
      `In ${show(config.path)}, add refractionPreset from '${TAILWIND_CONFIG}' to \`presets\` and '${contentPath(project, library, dirname(config.path))}' to \`content\`.`,
    )
  } else if (needsConfig) {
    const path = join(project.dir, CONFIG_NAME)
    writeFileSync(path, configSource(contentPath(project, library, project.dir)))
    done.push(`added ${show(path)}`)
    if (TAILWIND_IMPORT.test(main.text)) lines.push(`@config '${relative(dirname(main.path), path)}';`)
  }
  const borders = TAILWIND_IMPORT.test(main.text) && !setsBorderColor(styles) ? BORDERS : ''
  if (lines.length || borders) {
    writeFileSync(main.path, (lines.length ? insert(main, lines) : main.text) + borders)
    done.push(`edited ${show(main.path)}`)
  }
}

/** Imports have to come first in a stylesheet, so new ones go right after Tailwind's. */
function insert({ text }: TextFile, lines: string[]): string {
  const added = `${lines.join('\n')}\n`
  const found = TAILWIND_IMPORT.exec(text)
  if (!found) return added + text
  const end = found.index + found[0].length
  return `${text.slice(0, end)}${found[0].endsWith('\n') ? '' : '\n'}${added}${text.slice(end)}`
}

/** The library's files as Tailwind has to find them from a config in `from`. */
function contentPath(project: Project, library: string, from: string): string {
  const path = relative(from, join(findInstalled(project.dir, library)!.link, 'dist')).split('\\').join('/')
  return `${path.startsWith('.') ? path : `./${path}`}/**/*.{js,ts,astro}`
}

function configSource(content: string): string {
  return `import { refractionPreset } from '${TAILWIND_CONFIG}'

export default {
  presets: [refractionPreset],
  content: ['${content}'],
}
`
}
