import { existsSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import { CliError } from '../io.js'
import type { Context } from '../context.js'
import { declaredLibrary, packageRoot } from '../project/project.js'
import { findLibrary, isPub } from '../project/pub.js'
import { catalogFromTypes } from './installed.js'
import { CATALOG_SCHEMA, type Catalog, type Guide } from './types.js'

/** Where a published package keeps its CLI files. */
export const CLI_DIR = 'cli'
export const CATALOG_FILE = 'catalog.json'

export interface Loaded {
  catalog: Catalog
  /** Why the catalogue is not the installed version's own, when it is not. */
  note?: string
  /** Only the names are the installed version's; the props are a newer version's. */
  namesOnly?: true
}

export function readCatalog(file: string): Catalog | undefined {
  if (!existsSync(file)) return undefined
  const catalog = JSON.parse(readFileSync(file, 'utf8')) as Catalog
  return catalog.schema === CATALOG_SCHEMA ? catalog : undefined
}

/**
 * The catalogue of the version installed where the command runs, because an app may be on
 * another version than the CLI that was started. Falls back to the CLI's own, and says so.
 */
export function loadCatalog({ io, assetsDir }: Context, dir = io.cwd): Loaded {
  const own = readCatalog(join(assetsDir, CATALOG_FILE))
  if (!own) throw new CliError(`The catalogue is missing from ${assetsDir}.`, 'Install the package again.')
  const name = declaredLibrary(packageRoot(dir) ?? dir) ?? own.package
  const installed = findLibrary(dir, name)
  // A web catalogue says nothing true about a Flutter project, nor the other way round.
  const other = isPub(name) !== isPub(own.package)
  if (!installed && other) throw new CliError(`${name} is declared here and is not installed.`, isPub(name) ? 'Run `flutter pub get`.' : 'Install the packages of this project.')
  if (!installed || (installed.name === own.package && installed.version === own.version)) return { catalog: own }
  const theirs = readCatalog(join(installed.dir, CLI_DIR, CATALOG_FILE))
  if (theirs) return { catalog: theirs }
  if (other) {
    throw new CliError(`${installed.name} ${installed.version} is installed here and came without a catalogue.`, `Update ${installed.name}, or look at a copy from its repository, which has none until it is built.`)
  }
  const fromTypes = installed.name === own.package && !isPub(name) ? catalogFromTypes(installed, own) : undefined
  if (fromTypes) {
    return { catalog: fromTypes, namesOnly: true, note: `${installed.name} ${installed.version} came without a catalogue. Names are read from its types; props are those of ${own.version}.` }
  }
  return {
    catalog: own,
    note: `${installed.name} ${installed.version} is installed here and has no catalogue this CLI can read. This is ${own.package} ${own.version}, so check a prop against the installed types before you use it.`,
  }
}

export interface LoadedGuides extends Loaded {
  guides: Guide[]
}

/** The guides of the installed version, or the CLI's own when that version is from before there were any. */
export function loadGuides(context: Context): LoadedGuides {
  const loaded = loadCatalog(context)
  if (loaded.catalog.guides) return { ...loaded, guides: loaded.catalog.guides }
  const { package: name, version } = loaded.catalog
  const own = readCatalog(join(context.assetsDir, CATALOG_FILE))
  if (own?.package !== name || !own.guides) throw new CliError(`${name} ${version} came without guides.`, 'See what a newer version brings with `refraction update`.')
  return {
    ...loaded,
    guides: own.guides,
    note: `${name} ${version} is installed here and came without guides. These are those of ${own.version}, so look a component up with \`refraction show\` before you use it.`,
  }
}
