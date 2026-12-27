import { existsSync, readFileSync, statSync } from 'node:fs'
import { relative, resolve } from 'node:path'
import { loadGuides } from '../catalog/load.js'
import type { Context } from '../context.js'
import { CliError, type Result } from '../io.js'
import { judgeMap, type RuleName } from '../map/rules.js'
import { count } from '../text.js'

export interface MapOptions {
  strict?: boolean
}

/** Where the guide says to save it. */
const MAP_FILE = 'screen-map.md'

/** `refraction map [file]` */
export function map(context: Context, name: string | undefined, { strict }: MapOptions): Result {
  const { cwd } = context.io
  const path = resolve(cwd, name ?? MAP_FILE)
  if (!existsSync(path) || !statSync(path).isFile()) {
    throw new CliError(`There is no file ${name ?? MAP_FILE} here.`, 'Write it as `refraction guide product-structure` shows, or give its path.')
  }
  const { map: read, findings } = judgeMap(readFileSync(path, 'utf8'), loadGuides(context).guides)
  const file = relative(cwd, path) || path
  const errors = findings.filter(({ severity }) => severity === 'error').length
  const rules: Partial<Record<RuleName, number>> = {}
  for (const { rule } of findings) rules[rule] = (rules[rule] ?? 0) + 1
  const sizes = { people: read.people.length, tasks: read.tasks.length, objects: read.objects.length, areas: read.areas.length, screens: read.screens.length }
  return {
    data: { file, ...sizes, errors, warnings: findings.length - errors, rules, findings },
    text: [
      ...(findings.length ? [findings.map(({ line, severity, rule, message }) => `${file}:${line} ${severity} ${rule}: ${message}`).join('\n')] : []),
      `${count(sizes.areas, 'area')}, ${count(sizes.tasks, 'task')} and ${count(sizes.screens, 'screen')} checked, ${count(findings.length, 'finding')}.`,
      ...(findings.length ? ['`refraction guide product-structure` has the reasons.'] : []),
    ].join('\n\n'),
    exitCode: errors > 0 || (strict && findings.length > 0) ? 1 : 0,
  }
}
