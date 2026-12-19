import { relative } from 'node:path'
import type { Result } from '../io.js'
import type { Context } from '../context.js'
import { checkProject, type Check, type DoctorOptions, type Status } from '../doctor/checks.js'
import { checkFlutterProject } from '../doctor/flutter.js'
import { findBrowser } from '../browser/chrome.js'
import { skillStates } from '../skills/skills.js'
import { findLibrary } from '../project/pub.js'
import { findProjects, type Project } from '../project/project.js'
import { count, indent } from '../text.js'

const MARK: Record<Status, string> = { ok: '✓', info: 'i', warn: '!', fail: '✗' }

/** `refraction doctor` */
export async function doctor(context: Context, options: DoctorOptions): Promise<Result> {
  const { io } = context
  const projects = findProjects(io.cwd)
  const reports = []
  for (const project of projects) {
    const checks = await (project.kind === 'pub' ? checkFlutterProject : checkProject)(context, project, options)
    reports.push({ name: project.name, dir: relative(io.cwd, project.dir) || '.', checks })
  }
  const machine = [...checkVersions(projects), ...checkCatalogues(reports), checkBrowser(context), checkSkill(context)]
  const all = [...reports.flatMap((report) => report.checks), ...machine]
  const failed = all.filter((check) => check.status === 'fail').length
  const warned = all.filter((check) => check.status === 'warn').length
  const verdict = failed || warned ? `${count(failed, 'problem')}, ${count(warned, 'warning')}.` : 'No problems found.'
  return {
    data: { projects: reports, machine, problems: failed, warnings: warned },
    text: [...reports.map(({ name, dir, checks }) => `${name} (${dir})\n${reports.length > 1 ? printBriefly(checks) : print(checks)}`), `This machine and workspace\n${print(machine)}`, verdict].join('\n\n'),
    exitCode: failed ? 1 : 0,
  }
}

function print(checks: Check[]): string {
  return checks
    .map(({ status, message, fix }) => `  ${MARK[status]} ${indent(message, '    ').trimStart()}${fix && status !== 'ok' ? `\n      fix: ${fix}` : ''}`)
    .join('\n')
}

const CATALOGUE = 'catalogue'

/** Said once for a workspace, and not under each of its packages. */
function checkCatalogues(reports: { checks: Check[] }[]): Check[] {
  if (reports.length < 2) return []
  const without = reports.filter(({ checks }) => checks.some(({ name }) => name === CATALOGUE)).length
  if (!without) return []
  return [{ name: CATALOGUE, status: 'info', message: `${count(without, 'package')} here ${without === 1 ? 'is' : 'are'} on a version from before the catalogue. Their names are checked against their own types; props shown are a newer version's.`, fix: 'Run `refraction update` in each.' }]
}

/** In a workspace of many packages, what is fine is only counted. */
function printBriefly(checks: Check[]): string {
  const wrong = checks.filter(({ status }) => status === 'warn' || status === 'fail')
  const fine = checks.filter(({ status }) => status === 'ok').length
  return [...(wrong.length ? [print(wrong)] : []), ...(fine ? [`  ${MARK.ok} ${count(fine, 'check')} passed.`] : [])].join('\n')
}

/** Two versions in one page are two themes, two contexts and two copies of the code. */
function checkVersions(projects: Project[]): Check[] {
  if (projects.length < 2) return []
  const byVersion = Map.groupBy(
    projects.flatMap((project) => {
      const installed = project.library && findLibrary(project.dir, project.library)
      return installed ? [{ project: project.name, version: `${installed.name} ${installed.version}` }] : []
    }),
    ({ version }) => version,
  )
  const libraries = new Set([...byVersion.keys()].map((version) => version.split(' ')[0]))
  if (byVersion.size <= libraries.size) return [{ name: 'versions', status: 'ok', message: 'Every package is on the same version.' }]
  const lines = [...byVersion].sort(([a], [b]) => a.localeCompare(b, 'en', { numeric: true })).map(([version, uses]) => `${version}: ${uses.map((use) => use.project).join(', ')}`)
  return [{ name: 'versions', status: 'warn', message: `This workspace is on ${byVersion.size} versions:\n${lines.join('\n')}`, fix: 'Run `refraction update` in each package that is behind.' }]
}

function checkBrowser({ io }: Context): Check {
  const browser = findBrowser(io)
  if (browser) return { name: 'browser', status: 'ok', message: `preview, screen and layout will use ${browser}.` }
  return { name: 'browser', status: 'info', message: 'No Chrome or Chromium was found, so preview, screen and layout will not work.', fix: 'Install Chrome, or set CHROME_PATH.' }
}

function checkSkill(context: Context): Check {
  const states = skillStates(context)
  if (states.some(({ state }) => state === 'current')) return { name: 'skill', status: 'ok', message: 'Coding agents here have the Refraction skill.' }
  const outdated = states.some(({ state }) => state !== 'missing')
  const message = outdated ? 'The Refraction skill for coding agents is from another version.' : 'Coding agents here do not have the Refraction skill.'
  return { name: 'skill', status: 'info', message, fix: 'refraction skills add' }
}
