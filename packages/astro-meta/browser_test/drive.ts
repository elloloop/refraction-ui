import { expect, test, type Locator, type Page } from '@playwright/test'

export { expect, test }

/** An example stands on its page twice, as nothing may depend on being alone. */
export interface Copies {
  page: Page
  one: Locator
  two: Locator
  /** What the page has heard since the last time it was asked, as `name` and `detail` of each event. */
  heard: () => Promise<[name: string, detail: unknown][]>
}

interface Options {
  example?: string
  /** The events that `heard` tells of. */
  events?: string[]
  /** What the page is told before any of its scripts run. */
  before?: (page: Page) => Promise<unknown>
}

declare global {
  interface Window {
    __heard: [string, unknown][]
  }
}

/** Leaves the page for the list of adapters and comes back, both with a view transition. */
export async function comeBack(page: Page) {
  const path = new URL(page.url()).pathname
  // A dialog that starts open covers the link.
  await page.getByText('All', { exact: true }).dispatchEvent('click')
  await page.waitForURL('/')
  await page.goBack()
  await page.waitForURL(path)
  await expect(page.locator('main > section').first()).toBeAttached()
  // While it lasts, the pictures of both pages take what is pressed.
  await expect(page.locator('html')).not.toHaveAttribute('data-astro-transition')
}

/**
 * Checks what one adapter does in the browser: on the page as it loads, and
 * once more after the reader left it and came back with a view transition.
 */
export function drive(slug: string, does: string, check: (copies: Copies) => Promise<void>, options: Options = {}) {
  for (const arrival of ['loaded', 'come back to'])
    test(`${slug} ${does}, ${arrival}`, async ({ page }) => {
      const { example = 'default', events = [], before } = options
      await before?.(page)
      await page.addInitScript((names) => {
        window.__heard = []
        for (const name of names) document.addEventListener(name, (event) => window.__heard.push([name, (event as CustomEvent).detail]))
      }, events)
      await page.goto(`/${slug}/${example}/`)
      if (arrival === 'come back to') await comeBack(page)
      const copy = (number: number) => page.locator(`[data-example="${example}"][data-copy="${number}"]`)
      await check({ page, one: copy(1), two: copy(2), heard: () => page.evaluate(() => window.__heard.splice(0)) })
    })
}
