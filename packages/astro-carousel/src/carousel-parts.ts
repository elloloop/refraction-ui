import { generateId } from '@refraction-ui/shared'

/** How a part starts out: closed, and not yet tied to the others of its item. */
const PART = /data-rfr-carousel-(item|trigger|content)(?:="([^"]*)")? data-state="closed"/g

/**
 * Astro draws a part without telling it what is around it. So the carousel
 * reads its finished parts, opens the panels that are open from the start and
 * ties each title to its panel.
 *
 * A finished part has its state in front. That is how a carousel passes over
 * the parts of another one inside it.
 */
export function connectParts(html: string, isOpen: (value: string) => boolean): string {
  const items: { open: boolean; content: string }[] = []
  for (const [, kind, value] of html.matchAll(PART)) {
    if (kind === 'item') items.push({ open: isOpen(decodeURIComponent(value ?? '')), content: generateId('rfr-carousel') })
    // A page may have its own id on a panel, to link to it.
    else if (kind === 'content' && value && items.length > 0) items[items.length - 1].content = value
  }

  let index = -1
  return html.replace(PART, (part, kind: string, value: string) => {
    if (kind === 'item') index += 1
    const item = items[index]
    if (!item) return part
    const state = `data-state="${item.open ? 'open' : 'closed'}"`
    if (kind === 'item') return `${state} data-rfr-carousel-item="${value}"`
    if (kind === 'trigger')
      return `${state} data-rfr-carousel-trigger aria-expanded="${item.open}" aria-controls="${item.content}"`
    return `${state} data-rfr-carousel-content id="${item.content}"${item.open ? '' : ' hidden'}`
  })
}
