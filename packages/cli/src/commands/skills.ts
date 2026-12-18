import { relative } from 'node:path'
import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { CliError, type Result } from '../io.js'
import type { Context } from '../context.js'
import { addSkills, AGENT_FOLDERS, agentsHere, removeSkills, requireSkills, skillNames, skillStates, type Agent, type SkillChange } from '../skills/skills.js'
import { columns } from '../text.js'

export interface SkillOptions {
  agent?: string[]
  force?: boolean
}

function agentsFrom(context: Context, { agent }: SkillOptions): Agent[] {
  if (!agent?.length) return agentsHere(context)
  return agent.map((name) => {
    if (Object.hasOwn(AGENT_FOLDERS, name)) return name as Agent
    throw new CliError(`There is no agent called ${name}.`, `The agents are ${Object.keys(AGENT_FOLDERS).join(', ')}.`)
  })
}

/** `refraction skills list` */
export function listSkills(context: Context): Result {
  const skills = skillNames(context).map((name) => {
    const text = readFileSync(join(context.assetsDir, 'skills', name, 'SKILL.md'), 'utf8')
    return { name, description: /^description:\s*(.+)$/m.exec(text)?.[1] ?? '', installed: skillStates(context, [name]) }
  })
  const text = skills
    .map(({ name, description, installed }) => `${name}\n  ${description}\n${columns(installed.map(({ path, state }) => [relative(context.io.cwd, path), state]), '  ')}`)
    .join('\n\n')
  return { data: { skills }, text }
}

/** `refraction skills add [names…]` */
export function addSkill(context: Context, names: string[], options: SkillOptions): Result {
  return changed(context, addSkills(context, requireSkills(context, names), agentsFrom(context, options), options.force ?? false))
}

/** `refraction skills remove [names…]` */
export function removeSkill(context: Context, names: string[], options: SkillOptions): Result {
  const agents = options.agent?.length ? agentsFrom(context, options) : (Object.keys(AGENT_FOLDERS) as Agent[])
  return changed(context, removeSkills(context, requireSkills(context, names), agents, options.force ?? false))
}

function changed({ io }: Context, changes: SkillChange[]): Result {
  const kept = changes.some(({ change }) => change === 'kept')
  const rows = changes.map(({ path, change }) => [change, relative(io.cwd, path)])
  const text = [rows.length ? columns(rows) : 'Nothing to remove.', kept ? 'A kept file has edits that are not from Refraction. Replace it with --force.' : ''].filter(Boolean).join('\n\n')
  return { data: { changes }, text, exitCode: kept ? 1 : 0 }
}
