import { segmentedControlItemVariants, type SegmentedControlSize } from '@refraction-ui/segmented-control'

const ITEM =
  /<button data-rfr-segmented-item data-rfr-segmented-item-value="([^"]*)"(?: data-rfr-segmented-item-size="(sm|md)")? data-state="(checked|unchecked)" aria-checked="(?:true|false)" tabindex="(?:0|-1)"((?:"[^"]*"|[^">])*)>/g

const attribute = (text: string) => text.replace(/&/g, '&amp;').replace(/"/g, '&quot;')

/**
 * Astro draws an item without telling it what is around it. So the control
 * reads its finished items, gives them its size, marks the chosen one and
 * makes that the one Tab stops at. With none chosen Tab stops at the first
 * that can be, or the control cannot be reached from the keyboard. With `tabs`
 * each item is a tab that is selected or not.
 */
export function connectItems(html: string, value: string | undefined, size: SegmentedControlSize, tabs = false): string {
  const items = [...html.matchAll(ITEM)].map(([, name, , state, rest]) => ({
    chosen: value === undefined ? state === 'checked' : name === attribute(value),
    disabled: / disabled( |$)/.test(rest.replace(/"[^"]*"/g, '')),
  }))
  const chosen = items.findIndex((item) => item.chosen && !item.disabled)
  const stop = chosen === -1 ? items.findIndex((item) => !item.disabled) : chosen
  let i = -1
  return html.replace(ITEM, (_item, name: string, own: SegmentedControlSize | undefined, was: 'checked' | 'unchecked', rest: string) => {
    i += 1
    const state = items[i].chosen ? 'checked' : 'unchecked'
    const look = own ?? size
    const classes = rest
      .replace(
        attribute(segmentedControlItemVariants({ size: own ?? 'md', state: was })),
        () => attribute(segmentedControlItemVariants({ size: look, state })),
      )
      .replace(' role="radio"', tabs ? ' role="tab"' : ' role="radio"')
    return `<button data-rfr-segmented-item data-rfr-segmented-item-value="${name}" data-rfr-segmented-item-size="${look}" data-state="${state}" ${tabs ? 'aria-selected' : 'aria-checked'}="${items[i].chosen}" tabindex="${i === stop ? 0 : -1}"${classes}>`
  })
}
