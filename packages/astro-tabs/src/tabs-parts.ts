/** How a tab or a panel starts out: not yet tied to the other of its pair. */
const PART =
  /data-rfr-tab-(value|panel)="([^"]*)" data-state="(\w+)"(?: aria-selected="\w+" tabindex="-?\d")?(?: hidden)?(?: id="([^"]*)")?/g

const attribute = (text: string) => text.replace(/&/g, '&amp;').replace(/"/g, '&quot;')

/**
 * Astro draws a part without telling it what is around it. So Tabs reads its
 * finished parts, selects the tab that is selected from the start and ties
 * each tab to its panel.
 *
 * A finished part has its state in front. That is how Tabs passes over the
 * parts of other Tabs inside a panel.
 */
export function connectParts(html: string, value: string, idPrefix: string): string {
  const ids = { value: new Map<string, string>(), panel: new Map<string, string>() }
  for (const [, kind, name, , id] of html.matchAll(PART)) {
    // A page may have its own id on a part, to link to it.
    ids[kind as 'value' | 'panel'].set(name, id ?? `${idPrefix}-${kind === 'value' ? 'tab' : 'panel'}-${name}`)
  }

  return html.replace(PART, (_part, kind: string, name: string, state: string) => {
    const selected = value === '' ? state === 'active' : name === attribute(value)
    const start = `data-state="${selected ? 'active' : 'inactive'}" data-rfr-tab-${kind}="${name}"`
    const tab = ids.value.get(name)
    const panel = ids.panel.get(name)
    return kind === 'value'
      ? `${start} aria-selected="${selected}" tabindex="${selected ? 0 : -1}" id="${tab}"${panel ? ` aria-controls="${panel}"` : ''}`
      : `${start}${selected ? '' : ' hidden'} id="${panel}"${tab ? ` aria-labelledby="${tab}"` : ''}`
  })
}
