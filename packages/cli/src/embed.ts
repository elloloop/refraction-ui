import { chmodSync, cpSync, mkdirSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { CATALOG_FILE, CLI_DIR } from './catalog/load.js'
import { generateCatalog, type GenerateOptions } from './generate/index.js'
import type { Catalog } from './catalog/types.js'

export { pageFolder } from './generate/index.js'
export type { Drawing } from './commands/preview.js'

export interface EmbedOptions extends GenerateOptions {
  /** The published package the CLI goes into. */
  packageDir: string
}

/** The file a package's `bin` points at. */
export const BIN_FILE = 'refraction.js'

/**
 * Puts the CLI and this package's catalogue into a published package. It has a folder of
 * its own, because apps point Tailwind at `dist` and would pick up classes from these files.
 */
export function embedCli({ packageDir, ...options }: EmbedOptions): Catalog {
  const built = dirname(fileURLToPath(import.meta.url))
  const target = join(packageDir, CLI_DIR)
  rmSync(target, { recursive: true, force: true })
  mkdirSync(target, { recursive: true })
  const catalog = generateCatalog(options)
  writeFileSync(join(target, CATALOG_FILE), JSON.stringify(catalog))
  cpSync(join(built, BIN_FILE), join(target, BIN_FILE))
  chmodSync(join(target, BIN_FILE), 0o755)
  for (const folder of ['skills', 'templates']) cpSync(join(built, '..', folder), join(target, folder), { recursive: true })
  return catalog
}
