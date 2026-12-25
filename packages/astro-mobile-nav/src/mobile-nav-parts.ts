import { mobileNavContentVariants } from '@refraction-ui/mobile-nav'

const attribute = (text: string) => text.replace(/&/g, '&amp;').replace(/"/g, '&quot;')
const CONTENT = /<div data-rfr-mobile-nav-content data-state="closed"(?: id="([^"]*)")?/

/**
 * Astro draws a part without telling it what is around it. So the nav reads its
 * finished parts, ties the trigger to the content and opens them if it is open
 * from the start. A page may have its own id on the content, to link to it.
 */
export function connectParts(html: string, open: boolean, contentId: string): string {
  const id = CONTENT.exec(html)?.[1] ?? contentId
  const connected = html
    .replaceAll('<button data-rfr-mobile-nav-trigger aria-expanded="false"', `<button data-rfr-mobile-nav-trigger aria-expanded="${open}" aria-controls="${id}"`)
    .replace(CONTENT, `<div data-rfr-mobile-nav-content data-state="${open ? 'open' : 'closed'}" id="${id}"`)
  if (!open) return connected
  return connected
    .replace('<svg data-rfr-mobile-nav-icon="closed"', '$& hidden')
    .replace('<svg data-rfr-mobile-nav-icon="open" hidden', '<svg data-rfr-mobile-nav-icon="open"')
    .replace(
      `class="${attribute(mobileNavContentVariants({ state: 'closed' }))}`,
      () => `class="${attribute(mobileNavContentVariants({ state: 'open' }))}`,
    )
}
