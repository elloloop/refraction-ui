import { existsSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import { CliError } from '../io.js'
import type { Context } from '../context.js'
import { findInstalled, LIBRARIES } from '../project/packages.js'
import { packageRoot } from '../project/project.js'
import { readManifest, declaredRange } from '../project/packages.js'
import { catalogFromTypes } from './installed.js'
import { CATALOG_SCHEMA, type Catalog } from './types.js'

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
  const manifest = readManifest(packageRoot(dir) ?? dir)
  const name = LIBRARIES.find((library) => manifest && declaredRange(manifest, library)) ?? own.package
  const installed = findInstalled(dir, name)
  if (!installed || (installed.name === own.package && installed.version === own.version)) return { catalog: own }
  const theirs = readCatalog(join(installed.dir, CLI_DIR, CATALOG_FILE))
  if (theirs) return { catalog: theirs }
  const fromTypes = installed.name === own.package ? catalogFromTypes(installed, own) : undefined
  if (fromTypes) {
    return { catalog: fromTypes, namesOnly: true, note: `${installed.name} ${installed.version} came without a catalogue. Names are read from its types; props are those of ${own.version}.` }
  }
  return {
    catalog: own,
    note: `${installed.name} ${installed.version} is installed here and has no catalogue this CLI can read. This is ${own.package} ${own.version}, so check a prop against the installed types before you use it.`,
  }
}
