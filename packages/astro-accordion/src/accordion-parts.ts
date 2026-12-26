import { generateId, type HeadingTag } from '@refraction-ui/shared'

/** How a part starts out: closed, and not yet tied to the others of its item. */
const PART = /data-rfr-accordion-(item|trigger|content)(?:="([^"]*)")? data-state="closed"/g

/** The heading around a trigger, which is a button and so holds no heading of its own. */
const HEADING = /<h3 data-rfr-accordion-heading([^]*?)<\/h3>/g

/**
 * Astro draws a part without telling it what is around it. So the accordion
 * reads its finished parts, opens the items that are open from the start, ties
 * each heading to its content and gives the headings their level.
 *
 * A finished part has its state in front, and a finished heading no mark. That
 * is how an accordion passes over the parts of another one inside it.
 */
export function connectParts(html: string, isOpen: (value: string) => boolean, heading: HeadingTag = 'h3'): string {
  const items: { open: boolean; trigger: string; content: string }[] = []
  for (const [, kind, value] of html.matchAll(PART)) {
    if (kind === 'item') {
      const id = generateId('rfr-accordion')
      items.push({ open: isOpen(decodeURIComponent(value ?? '')), trigger: `${id}-trigger`, content: `${id}-content` })
    } else if (value && items.length > 0) {
      // A page may have its own id on a part, to link to it.
      items[items.length - 1][kind as 'trigger' | 'content'] = value
    }
  }

  let index = -1
  const leveled = html.replace(HEADING, (_, rest: string) => `<${heading}${rest}</${heading}>`)
  return leveled.replace(PART, (part, kind: string, value: string) => {
    if (kind === 'item') index += 1
    const item = items[index]
    if (!item) return part
    const state = `data-state="${item.open ? 'open' : 'closed'}"`
    if (kind === 'item') return `${state} data-rfr-accordion-item="${value}"`
    if (kind === 'trigger')
      return `${state} data-rfr-accordion-trigger id="${item.trigger}" aria-expanded="${item.open}" aria-controls="${item.content}"`
    return `${state} data-rfr-accordion-content id="${item.content}" aria-labelledby="${item.trigger}"${item.open ? '' : ' hidden'}`
  })
}
