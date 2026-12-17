import { findPart } from './search.js'
import type { Catalog, Prop } from './types.js'

export interface PartChange {
  name: string
  /** What stops code that uses it today from working. */
  breaking: string[]
  /** Names of props it gained. */
  added: string[]
}

/** What changed between two versions in the named exports. Unchanged ones are left out. */
export function compareParts(from: Catalog, to: Catalog, names: string[]): PartChange[] {
  return names.flatMap((name): PartChange[] => {
    if (!from.exports[name]) return []
    if (!to.exports[name]) return [{ name, breaking: ['is no longer exported'], added: [] }]
    const before = findPart(from, name)?.part.props ?? []
    const after = findPart(to, name)?.part.props ?? []
    const change = { name, breaking: breakingChanges(before, after), added: after.filter((prop) => !before.some(({ name: old }) => old === prop.name)).map((prop) => prop.name) }
    return change.breaking.length || change.added.length ? [change] : []
  })
}

function breakingChanges(before: Prop[], after: Prop[]): string[] {
  const changes = before.flatMap((old) => {
    const now = after.find((prop) => prop.name === old.name)
    if (!now) return [`${old.name} was removed`]
    if (now.required && !old.required) return [`${old.name} is now required`]
    return accepts(now.type, old.type) ? [] : [`${old.name} was ${old.type} and is now ${now.type}`]
  })
  const demanded = after.filter((prop) => prop.required && !before.some((old) => old.name === prop.name))
  return [...changes, ...demanded.map((prop) => `${prop.name} is new and required`)]
}

const LITERAL = /^(?:"[^"]*"|[\d.-]+)$/

/** Whether every value the old type allowed is still allowed. Exact for lists of values. */
function accepts(now: string, old: string): boolean {
  if (now === old) return true
  const values = (type: string) => type.split(' | ')
  return values(old).every((value) => LITERAL.test(value) && values(now).includes(value))
}

export function newComponents(from: Catalog, to: Catalog): string[] {
  const before = new Set(from.components.map((component) => component.id))
  return to.components.map((component) => component.id).filter((id) => !before.has(id))
}
