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

/**
 * Astro draws an item without telling it what is around it. So the group reads
 * its finished items, checks the one that is chosen from the start, and
 * disables them all if the group is disabled.
 */
export function connectItems(html: string, value: string | undefined, disabled: boolean): string {
  return html.replace(ITEM, (item, name: string) => {
    const known = value !== undefined && name === attribute(value) && item.includes('aria-checked="false"') ? check(item) : item
    return disabled ? disable(known) : known
  })
}
