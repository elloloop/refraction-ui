import { readFileSync } from 'node:fs'
import { join, relative, resolve } from 'node:path'
import { CliError, type Result } from '../io.js'
import type { Context } from '../context.js'
import { loadCatalog } from '../catalog/load.js'
import { RULES, type Finding, type RuleName } from '../check/rules.js'
import { isIgnored, readSettings, ruleNamed } from '../check/settings.js'
import { checkSource, isInterfaceFile } from '../check/source.js'
import { changedLines } from '../project/files.js'
import { displayPath, findProjects, type Project } from '../project/project.js'
import { count } from '../text.js'

export interface CheckOptions {
  since?: string
  rule?: string[]
  strict?: boolean
  summary?: boolean
  all?: boolean
}

export interface FileFinding extends Finding {
  file: string
}

/** Enough to work through in one go. An agent pays for every line it reads. */
const LISTED = 50
const TEST_FILE = /(^|\/)(__tests__|__mocks__|e2e|tests?|integration_test|\.storybook)\/|\.(test|spec|stories)\.\w+$|_test\.dart$/

/** The files of a project the rules are about: its own interface code, not its tests. */
export function interfaceFiles(project: Project): string[] {
  const settings = readSettings(project.manifest)
  return project.files.filter((file) => isInterfaceFile(project, file) && !TEST_FILE.test(file) && !isIgnored(file, settings))
}

/** `refraction check [paths…]` */
export function check(context: Context, paths: string[], options: CheckOptions): Result {
  const { cwd } = context.io
  const only = options.rule?.map(ruleNamed)
  const wanted = paths.map((path) => resolve(cwd, path))
  const findings: FileFinding[] = []
  const unreadable: string[] = []
  const notes = new Set<string>()
  let files = 0

  for (const project of findProjects(cwd)) {
    const { catalog, note, namesOnly } = loadCatalog(context, project.dir)
    // This command reads names alone, and those are the installed version's own.
    if (note && !namesOnly) notes.add(note)
    const { off } = readSettings(project.manifest)
    const changed = options.since ? changedSince(project.dir, options.since) : undefined
    for (const file of interfaceFiles(project)) {
      const path = join(project.dir, file)
      if (wanted.length && !wanted.some((root) => !relative(root, path).startsWith('..'))) continue
      if (changed && !changed.has(file)) continue
      files++
      const checked = checkSource(project, file, readFileSync(path, 'utf8'), catalog)
      const name = displayPath(cwd, project, file)
      if (checked.error) unreadable.push(`${name}: ${checked.error}`)
      const lines = changed?.get(file)
      for (const finding of checked.findings) {
        if (off.has(finding.rule) || (only && !only.includes(finding.rule)) || (lines && !lines.has(finding.line))) continue
        findings.push({ file: name, ...finding })
      }
    }
  }

  const errors = findings.filter((finding) => finding.severity === 'error').length
  const failed = errors > 0 || unreadable.length > 0 || (options.strict && findings.length > 0)
  const rules = countByRule(findings)
  const listed = options.summary ? [] : options.all ? findings : errorsFirst(findings).slice(0, LISTED)
  const omitted = findings.length - listed.length
  return {
    data: { files, errors, warnings: findings.length - errors, rules, findings: listed, omitted, unreadable, notes: [...notes] },
    text: report({ files, total: findings.length, listed, omitted: options.summary ? 0 : omitted, rules, unreadable, notes: [...notes] }),
    exitCode: failed ? 1 : 0,
  }
}

function changedSince(dir: string, ref: string) {
  const changed = changedLines(dir, ref)
  if (!changed) throw new CliError(`git cannot compare this project with ${ref}.`, 'Give a branch or commit that exists here.')
  return changed
}

function countByRule(findings: FileFinding[]): Partial<Record<RuleName, number>> {
  const rules: Partial<Record<RuleName, number>> = {}
  for (const name of Object.keys(RULES) as RuleName[]) {
    const total = findings.filter((finding) => finding.rule === name).length
    if (total) rules[name] = total
  }
  return rules
}

/** So that what is cut from a long list is never an import that breaks the build. */
function errorsFirst(findings: FileFinding[]): FileFinding[] {
  const isError = ({ severity }: FileFinding) => severity === 'error'
  return [...findings.filter(isError), ...findings.filter((finding) => !isError(finding))]
}

interface Report {
  files: number
  total: number
  listed: FileFinding[]
  omitted: number
  rules: Partial<Record<RuleName, number>>
  unreadable: string[]
  notes: string[]
}

function report({ files, total, listed, omitted, rules, unreadable, notes }: Report): string {
  const blocks = notes.map((note) => `note: ${note}`)
  if (listed.length) blocks.push(listed.map(({ file, line, column, severity, rule, message }) => `${file}:${line}:${column} ${severity} ${rule}: ${message}`).join('\n'))
  if (omitted) blocks.push(`${omitted} more are not listed. Narrow it with a path, --since or --rule, or list them with --all.`)
  if (unreadable.length) blocks.push(`Could not read ${count(unreadable.length, 'file')}:\n${unreadable.map((line) => `  ${line}`).join('\n')}`)
  const totals = Object.entries(rules).map(([rule, total]) => `  ${rule}: ${total}`)
  blocks.push([`${count(files, 'file')} checked, ${count(total, 'finding')}${totals.length ? ':' : '.'}`, ...totals].join('\n'))
  return blocks.join('\n\n')
}
