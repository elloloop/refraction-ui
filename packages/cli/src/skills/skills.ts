import { createHash } from 'node:crypto'
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { CliError } from '../io.js'
import type { Context } from '../context.js'
import { git } from '../project/files.js'
import { packageRoot } from '../project/project.js'

/** Where each kind of agent looks for skills, in the project's top folder. */
export const AGENT_FOLDERS = { claude: '.claude', agents: '.agents' } as const
export type Agent = keyof typeof AGENT_FOLDERS
const AGENTS = Object.keys(AGENT_FOLDERS) as Agent[]
const SKILL_FILE = 'SKILL.md'

/** `edited` was changed by someone since it was installed; `outdated` was not, and is from another version. */
export type State = 'missing' | 'current' | 'outdated' | 'edited'

export interface SkillState {
  skill: string
  agent: Agent
  path: string
  state: State
}

export function skillNames({ assetsDir }: Context): string[] {
  return readdirSync(join(assetsDir, 'skills')).sort()
}

/** Agents read skills from the top of the repository, not from the package inside it. */
export function skillRoot({ io }: Context): string {
  return git(io.cwd, ['rev-parse', '--show-toplevel'])?.trim() || packageRoot(io.cwd) || io.cwd
}

function shipped({ assetsDir }: Context, skill: string): string {
  return readFileSync(join(assetsDir, 'skills', skill, SKILL_FILE), 'utf8')
}

const STAMP = /^<!-- refraction-skill ([0-9a-f]{16}) -->\n?/m

/** Records what was installed, so a later run can tell an edit from an older version. */
function stamp(text: string): string {
  const digest = createHash('sha256').update(text).digest('hex').slice(0, 16)
  return `${text.trimEnd()}\n\n<!-- refraction-skill ${digest} -->\n`
}

function stateOf(path: string, current: string): State {
  if (!existsSync(path)) return 'missing'
  const text = readFileSync(path, 'utf8')
  if (text === stamp(current)) return 'current'
  const recorded = STAMP.exec(text)
  const body = recorded ? `${text.slice(0, recorded.index).trimEnd()}\n` : text
  return recorded && stamp(body) === text ? 'outdated' : 'edited'
}

export function skillStates(context: Context, skills = skillNames(context), agents: Agent[] = AGENTS): SkillState[] {
  const root = skillRoot(context)
  return skills.flatMap((skill) =>
    agents.map((agent) => {
      const path = join(root, AGENT_FOLDERS[agent], 'skills', skill, SKILL_FILE)
      return { skill, agent, path, state: stateOf(path, shipped(context, skill)) }
    }),
  )
}

/** The agents this project is set up for, or all of them when it is set up for none. */
export function agentsHere(context: Context): Agent[] {
  const root = skillRoot(context)
  const present = AGENTS.filter((agent) => existsSync(join(root, AGENT_FOLDERS[agent])))
  return present.length ? present : AGENTS
}

export interface SkillChange extends SkillState {
  change: 'added' | 'updated' | 'unchanged' | 'removed' | 'kept'
}

export function addSkills(context: Context, skills: string[], agents: Agent[], force: boolean): SkillChange[] {
  return skillStates(context, skills, agents).map((found) => {
    if (found.state === 'current') return { ...found, change: 'unchanged' }
    // Somebody's own words are in it, so it is only replaced when they say so.
    if (found.state === 'edited' && !force) return { ...found, change: 'kept' }
    mkdirSync(dirname(found.path), { recursive: true })
    writeFileSync(found.path, stamp(shipped(context, found.skill)))
    return { ...found, state: 'current', change: found.state === 'missing' ? 'added' : 'updated' }
  })
}

export function removeSkills(context: Context, skills: string[], agents: Agent[], force: boolean): SkillChange[] {
  return skillStates(context, skills, agents).flatMap((found): SkillChange[] => {
    if (found.state === 'missing') return []
    if (found.state === 'edited' && !force) return [{ ...found, change: 'kept' }]
    rmSync(dirname(found.path), { recursive: true })
    return [{ ...found, state: 'missing', change: 'removed' }]
  })
}

export function requireSkills(context: Context, names: string[]): string[] {
  const known = skillNames(context)
  const unknown = names.find((name) => !known.includes(name))
  if (unknown) throw new CliError(`There is no skill called ${unknown}.`, `The skills are ${known.join(', ')}.`)
  return names.length ? names : known
}
