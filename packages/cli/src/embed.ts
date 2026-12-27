import { chmodSync, cpSync, mkdirSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { SKILL, TEMPLATE } from './catalog/frameworks.js'
import { CATALOG_FILE, CLI_DIR } from './catalog/load.js'
import { generateCatalog, type GenerateOptions } from './generate/index.js'
import { generateFlutterCatalog, type FlutterOptions } from './generate/flutter.js'
import { generateGuides, type GuideSources } from './generate/guides.js'
import type { Catalog } from './catalog/types.js'

export { pageFolder } from './generate/index.js'
export type { Drawing } from './commands/preview.js'
export type { DartApi } from './generate/dart-api.js'

export interface EmbedOptions extends GenerateOptions, GuideSources {
  /** The published package the CLI goes into. */
  packageDir: string
}

/** The file a package's `bin` points at. */
export const BIN_FILE = 'refraction.js'

/**
 * Puts the CLI and this package's catalogue into a published package. It has a folder of
 * its own, because apps point Tailwind at `dist` and would pick up classes from these files.
 */
export function embedCli({ packageDir, guidesDir, layoutsDir, ...options }: EmbedOptions): Catalog {
  return embed(packageDir, generateCatalog(options), { guidesDir, layoutsDir })
}

export interface EmbedFlutterOptions extends FlutterOptions, GuideSources {
  /** The Flutter package the CLI goes into. */
  packageDir: string
}

/** The same for a Flutter package, where `dart run <package>:refraction` starts it. */
export function embedFlutterCli({ packageDir, guidesDir, layoutsDir, ...options }: EmbedFlutterOptions): Catalog {
  return embed(packageDir, generateFlutterCatalog(options), { guidesDir, layoutsDir })
}

function embed(packageDir: string, generated: Catalog, sources: GuideSources): Catalog {
  const { framework } = generated
  // A guide names components by the ids of the React package, and the other two do not have every one.
  const components = framework === 'react' ? generated.components.map(({ id }) => id) : undefined
  const catalog = { ...generated, guides: generateGuides({ ...sources, framework, components }) }
  const built = dirname(fileURLToPath(import.meta.url))
  const target = join(packageDir, CLI_DIR)
  rmSync(target, { recursive: true, force: true })
  mkdirSync(target, { recursive: true })
  writeFileSync(join(target, CATALOG_FILE), JSON.stringify(catalog))
  cpSync(join(built, BIN_FILE), join(target, BIN_FILE))
  chmodSync(join(target, BIN_FILE), 0o755)
  // A package brings the skill and the app template of its own framework, and nobody else's.
  for (const [folder, name] of [['skills', SKILL[framework]], ['templates', TEMPLATE[framework]]]) {
    cpSync(join(built, '..', folder, name), join(target, folder, name), { recursive: true })
  }
  return catalog
}
