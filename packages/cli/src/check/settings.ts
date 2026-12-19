import { CliError } from '../io.js'
import type { Manifest } from '../project/packages.js'
import { RULES, type RuleName } from './rules.js'

/** The `refraction.check` key of a package.json. */
export interface CheckSettings {
  /** Folders and files to leave out, relative to the package. */
  ignore: string[]
  off: Set<RuleName>
}

export function isRule(name: string): name is RuleName {
  return Object.hasOwn(RULES, name)
}

export function ruleNamed(name: string): RuleName {
  if (isRule(name)) return name
  throw new CliError(`There is no rule called ${name}.`, `The rules are ${Object.keys(RULES).join(', ')}.`)
}

export function readSettings({ refraction }: Manifest): CheckSettings {
  const check = (refraction as { check?: { ignore?: unknown; off?: unknown } } | undefined)?.check ?? {}
  return {
    ignore: list(check.ignore, 'refraction.check.ignore').map((path) => path.replace(/^\.\//, '').replace(/\/$/, '')),
    off: new Set(list(check.off, 'refraction.check.off').map(ruleNamed)),
  }
}

function list(value: unknown, name: string): string[] {
  if (value === undefined) return []
  if (Array.isArray(value) && value.every((item) => typeof item === 'string')) return value
  throw new CliError(`${name} in package.json or pubspec.yaml must be a list of names.`)
}

export function isIgnored(file: string, { ignore }: CheckSettings): boolean {
  return ignore.some((path) => file === path || file.startsWith(`${path}/`))
}
