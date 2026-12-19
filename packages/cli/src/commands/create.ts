import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs'
import { basename, dirname, join, relative, resolve } from 'node:path'
import { CliError, type Result } from '../io.js'
import type { Context } from '../context.js'
import { CATALOG_FILE, readCatalog } from '../catalog/load.js'
import { TEMPLATE } from '../catalog/frameworks.js'
import { packageManagerOf } from '../project/packages.js'

const PACKAGE_NAME = /^[a-z0-9][a-z0-9._-]*$/
/** A Dart package is named as a Dart identifier is. */
const DART_NAME = /^[a-z][a-z0-9_]*$/
/** npm leaves a .gitignore out of a package, so the templates carry it under this name. */
const RENAMED: Record<string, string> = { _gitignore: '.gitignore' }
/**
 * A template file may end in this, and is written without it. The Flutter template's files do: they
 * ship inside a Dart package, where a Dart tool would read a pubspec or a .dart file as that package's own.
 */
const HELD = '.tmpl'

export interface CreateOptions {
  name?: string
  force?: boolean
  dryRun?: boolean
}

/** `refraction create <folder>` */
export function create({ io, assetsDir }: Context, folder: string, options: CreateOptions): Result {
  const catalog = readCatalog(join(assetsDir, CATALOG_FILE))
  if (!catalog) throw new CliError(`The catalogue is missing from ${assetsDir}.`, 'Install the package again.')
  const target = resolve(io.cwd, folder)
  const name = options.name ?? basename(target)
  const flutter = catalog.framework === 'flutter'
  if (flutter && !DART_NAME.test(name)) throw new CliError(`${name} cannot be the name of a Dart package.`, 'Give one with --name: lower-case letters, digits and underscores.')
  if (!PACKAGE_NAME.test(name)) throw new CliError(`${name} cannot be a package name.`, 'Give one with --name: lower-case letters, digits, dots and dashes.')
  if (!options.force && existsSync(target) && readdirSync(target).length) throw new CliError(`${folder} is not empty.`, 'Choose another folder, or add --force to write into it.')

  const template = join(assetsDir, 'templates', TEMPLATE[catalog.framework])
  const files = readdirSync(template, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) => join(entry.parentPath, entry.name))
    .sort()
    .map((path) => {
      const inside = relative(template, path)
      const file = basename(inside)
      const renamed = join(dirname(inside), RENAMED[file] ?? (file.endsWith(HELD) ? file.slice(0, -HELD.length) : file))
      return { path: renamed, text: readFileSync(path, 'utf8').replaceAll('{{name}}', name).replaceAll('{{version}}', catalog.version) }
    })
  if (!options.dryRun) {
    for (const { path, text } of files) {
      mkdirSync(dirname(join(target, path)), { recursive: true })
      writeFileSync(join(target, path), text)
    }
  }
  const manager = packageManagerOf(dirname(target))
  // Each framework's CLI makes apps for that framework, on the version it came with. Flutter adds the platforms itself.
  const next = flutter ? [`cd ${folder}`, 'flutter create .', 'flutter run'] : [`cd ${folder}`, `${manager} install`, `${manager} run dev`]
  return {
    data: { name, dir: target, files: files.map(({ path }) => path), dryRun: options.dryRun ?? false, next },
    text: `${options.dryRun ? 'Would create' : 'Created'} ${name} in ${target}\n${files.map(({ path }) => `  ${path}`).join('\n')}\n\nNext:\n${next.map((line) => `  ${line}`).join('\n')}`,
  }
}
