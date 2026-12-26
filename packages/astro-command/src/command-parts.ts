import { generateId } from '@refraction-ui/shared'

/** A part that is not yet tied to the others: its hook is its first attribute. */
const PART = /<([a-z][\w-]*) data-rfr-command-(input|list|item)(?:="([^"]*)")?((?:[^>"]|"[^"]*")*)/g
const EMPTY = /(<div data-rfr-command-empty(?:[^>"]|"[^"]*")*?) hidden(?=[ >])/g

/**
 * Astro draws a part without telling it what is around it. So the palette reads
 * its finished parts, ties the field to the list and highlights the first item
 * that can be chosen.
 */
export function connectParts(html: string): { html: string; listId: string } {
  const parts = [...html.matchAll(PART)]
  // A page may have its own id on a part, to link to it.
  const ids = parts.map(([, , part, own]) => own || generateId(`rfr-command-${part}`))
  const list = ids[parts.findIndex(([, , part]) => part === 'list')] ?? generateId('rfr-command-list')
  const first = parts.findIndex(([, , part, , rest]) => part === 'item' && !/ data-disabled[ =]/.test(rest))

  let index = -1
  const connected = html.replace(PART, (_, tag: string, part: string, _own, rest: string) => {
    index += 1
    const start = `<${tag} id="${ids[index]}"`
    if (part === 'list') return `${start} data-rfr-command-list${rest}`
    if (part === 'input')
      return `${start} aria-controls="${list}"${first < 0 ? '' : ` aria-activedescendant="${ids[first]}"`} data-rfr-command-input${rest}`
    return index === first
      ? `${start} data-selected data-rfr-command-item${rest.replace(' aria-selected="false"', ' aria-selected="true"')}`
      : `${start} data-rfr-command-item${rest}`
  })
  // With nothing to choose from, the palette says so from the start.
  const isEmpty = !parts.some(([, , part]) => part === 'item')
  return { html: isEmpty ? connected.replace(EMPTY, '$1') : connected, listId: list }
}
