import { generateId } from '@refraction-ui/shared'
import { takeChildren } from './as-child.js'

/** A part that is not yet tied to the other: its hook is its first attribute. */
const PART = /<([a-z][\w-]*) data-rfr-popover-(trigger|content)(?:="([^"]*)")?((?:[^>"]|"[^"]*")*)/g

/**
 * Astro draws a part without telling it what is around it. So the popover reads
 * its finished parts, ties the trigger to the content and shows the content if
 * it is open from the start.
 *
 * A finished part has another attribute in front of its hook. That is how a
 * popover passes over the parts of another one inside it.
 */
export function connectParts(slot: string, isOpen: boolean): string {
  const html = takeChildren(slot)
  // A page may have its own id on the content, to link to it.
  const own = [...html.matchAll(PART)].find(([, , part, id]) => part === 'content' && id)?.[3]
  const id = own ?? generateId('rfr-popover')
  return html.replace(PART, (_, tag: string, part: string, _own, rest: string) =>
    part === 'trigger'
      ? `<${tag} aria-expanded="${isOpen}" aria-controls="${id}" data-rfr-popover-trigger${rest}`
      : `<${tag} id="${id}" data-state="${isOpen ? 'open' : 'closed'}" data-rfr-popover-content${isOpen ? rest.replace(/ hidden(?= |$)/, '') : rest}`,
  )
}
