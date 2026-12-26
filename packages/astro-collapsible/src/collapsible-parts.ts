/** How a part starts out: not yet tied to the other one. */
const PART = /data-rfr-collapsible-(trigger|content) data-state="\w+"(?: aria-expanded="\w+")?(?: hidden)?(?: id="([^"]*)")?/g

/**
 * Astro draws a part without telling it what is around it. So the collapsible
 * reads its finished parts, opens them if it is open from the start and ties
 * the trigger to the content.
 *
 * A finished part has its state in front. That is how a collapsible passes
 * over the parts of another one inside it.
 */
export function connectParts(html: string, open: boolean, disabled: boolean, contentId: string): string {
  const content = [...html.matchAll(PART)].find(([, kind]) => kind === 'content')
  // A page may have its own id on a part, to link to it.
  const controlled = content?.[2] ?? contentId
  return html.replace(PART, (_part, kind: string, id?: string) => {
    const start = `data-state="${open ? 'open' : 'closed'}" data-rfr-collapsible-${kind}`
    return kind === 'trigger'
      ? `${start} aria-expanded="${open}"${content ? ` aria-controls="${controlled}"` : ''}${id ? ` id="${id}"` : ''}${disabled ? ' disabled data-disabled' : ''}`
      : `${start}${open ? '' : ' hidden'} id="${controlled}"`
  })
}
