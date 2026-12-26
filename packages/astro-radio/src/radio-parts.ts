import { radioCircleVariants, radioDotClass, radioItemVariants } from '@refraction-ui/radio'

const ITEM = /<label data-rfr-radio-item-label="([^"]*)"[\s\S]*?<\/label>/g

const attribute = (text: string) => text.replace(/&/g, '&amp;').replace(/"/g, '&quot;')

const check = (item: string) =>
  item
    .replace('data-state="unchecked"', 'data-state="checked"')
    .replace('aria-checked="false"', 'aria-checked="true"')
    .replace('tabindex="-1"', 'tabindex="0"')
    .replace(attribute(radioCircleVariants({ checked: 'false' })), () => attribute(radioCircleVariants({ checked: 'true' })))
    .replace(/>\s*<\/button>/, `><span class="${attribute(radioDotClass)}" data-rfr-radio-dot></span></button>`)

const disable = (item: string) =>
  item.includes(' disabled')
    ? item
    : item
        .replace(' data-state=', ' data-disabled="true" data-state=')
        .replace(' role="radio"', ' role="radio" aria-disabled="true" disabled')
        .replace(attribute(radioItemVariants({ disabled: 'false' })), () => attribute(radioItemVariants({ disabled: 'true' })))

const stopAt = (item: string) => item.replace('tabindex="-1"', 'tabindex="0"')

/**
 * Astro draws an item without telling it what is around it. So the group reads
 * its finished items, checks the one that is chosen from the start, and
 * disables them all if the group is disabled. Tab stops at the chosen item, or
 * at the first one that can be chosen while none is.
 */
export function connectItems(html: string, value: string | undefined, disabled: boolean): string {
  const items = html.replace(ITEM, (item, name: string) => {
    const known = value !== undefined && name === attribute(value) && item.includes('aria-checked="false"') ? check(item) : item
    return disabled ? disable(known) : known
  })
  const open = [...items.matchAll(ITEM)].map(([item]) => item).filter((item) => !item.includes(' disabled'))
  if (open.length === 0 || open.some((item) => item.includes('aria-checked="true"'))) return items
  return items.replace(open[0], () => stopAt(open[0]))
}
