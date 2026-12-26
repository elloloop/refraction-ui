import { generateId } from '@refraction-ui/shared'
import { takeChildren } from './as-child.js'

/** A part that is not yet tied to the others: its hook is its first attribute. */
const partOf = (name: string) =>
  new RegExp(`<([a-z][\\w-]*) data-rfr-${name}-(trigger|overlay|content|title|description)(?:="([^"]*)")?((?:[^>"]|"[^"]*")*)`, 'g')

/**
 * Astro draws a part without telling it what is around it. So the dialog reads
 * its finished parts, names the panel after its title and description, ties the
 * trigger to it, and shows the panel if it is open from the start.
 *
 * A finished part has another attribute in front of its hook. That is how a
 * dialog passes over the parts of another one inside it.
 *
 * `name` is what the hooks call it. A sheet has the same parts.
 */
export function connectParts(slot: string, isOpen: boolean, isModal: boolean, name = 'dialog'): string {
  const html = takeChildren(slot)
  const PART = partOf(name)
  const ids: Record<string, string> = {}
  // A page may have its own id on a part, to link to it.
  for (const [, , part, own] of html.matchAll(PART)) ids[part] ??= own || generateId(`rfr-${name}-${part}`)

  const state = isOpen ? 'open' : 'closed'
  const reference = (attribute: string, id: string | undefined, rest: string) =>
    id === undefined || rest.includes(` ${attribute}=`) ? '' : ` ${attribute}="${id}"`
  return html.replace(PART, (_, tag: string, part: string, _own, rest: string) => {
    const hook = `data-rfr-${name}-${part}`
    const shown = isOpen ? rest.replace(/ hidden(?= |$)/, '') : rest
    if (part === 'trigger') return `<${tag} aria-expanded="${isOpen}"${reference('aria-controls', ids.content, rest)} ${hook}${rest}`
    if (part === 'overlay') return `<${tag} data-state="${state}" ${hook}${shown}`
    if (part !== 'content') return `<${tag} id="${ids[part]}" ${hook}${rest}`
    const names = reference('aria-labelledby', ids.title, rest) + reference('aria-describedby', ids.description, rest)
    return `<${tag} id="${ids.content}" data-state="${state}"${reference('aria-modal', String(isModal), rest)}${names} ${hook}${shown}`
  })
}
