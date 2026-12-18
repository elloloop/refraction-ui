import { CliError, type Result } from '../io.js'
import type { Context } from '../context.js'
import { loadCatalog } from '../catalog/load.js'
import { findBrowser } from '../browser/chrome.js'
import { findInstalled, packageManagerOf, PUBLISHED } from '../project/packages.js'
import { packageRoot } from '../project/project.js'
import { columns } from '../text.js'

const ALSO_SHOWN = ['react', 'astro', 'tailwindcss']

/** `refraction info [field]` */
export function info(context: Context, field?: string): Result {
  const { io } = context
  const root = packageRoot(io.cwd)
  const { catalog } = loadCatalog(context)
  const fields: Record<string, string> = {
    cli: context.assetsDir,
    catalogue: `${catalog.package} ${catalog.version}`,
    project: root ?? 'none',
    'package-manager': packageManagerOf(io.cwd),
    node: io.nodeVersion,
    browser: findBrowser(io) ?? 'none',
  }
  for (const name of [...PUBLISHED, ...ALSO_SHOWN]) fields[name] = findInstalled(io.cwd, name)?.version ?? 'not installed'
  if (!field) return { data: fields, text: columns(Object.entries(fields).map(([name, value]) => [`${name}:`, value])) }
  if (!Object.hasOwn(fields, field)) throw new CliError(`There is no field called ${field}.`, `The fields are ${Object.keys(fields).join(', ')}.`)
  return { data: { [field]: fields[field] }, text: fields[field] }
}
