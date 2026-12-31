import { test, expect, type Page } from '@playwright/test'

const primary = (page: Page) =>
  page.evaluate(() => getComputedStyle(document.documentElement).getPropertyValue('--primary').trim())

test('a config pasted into the editor is on the components pages, until it is reset', async ({ page }) => {
  // The site is compiled page by page while it is visited.
  test.slow()
  await page.goto('/theme/editor')
  await page.waitForLoadState('networkidle')
  const config = page.locator('textarea')
  await config.fill(':root { --primary: 12 80% 40%; }\n.dark { --primary: 12 80% 70%; }')
  await page.getByRole('button', { name: 'Apply', exact: true }).click()
  await expect(page.getByText('2 variables applied')).toBeVisible()

  // By a link of the site, which keeps the page, and by a new load.
  await page.evaluate(() => document.querySelector<HTMLAnchorElement>('a[href^="/components"]')!.click())
  await page.waitForURL(/\/components/)
  await expect.poll(() => primary(page)).toBe('12 80% 40%')
  await page.goto('/components/button')
  await expect(page.getByTestId('theme-switcher')).toHaveAccessibleName('Theme: Your theme')
  expect(await primary(page)).toBe('12 80% 40%')
  await page.evaluate(() => document.documentElement.classList.add('dark'))
  expect(await primary(page)).toBe('12 80% 70%')

  await page.goto('/theme/editor')
  await expect(config).toHaveValue(/12 80% 40%/)
  await page.getByRole('button', { name: 'Reset to Default' }).click()
  await page.goto('/components/button')
  await expect(page.getByTestId('theme-switcher')).toHaveAccessibleName('Theme: Refraction')
  expect(await primary(page)).not.toBe('12 80% 40%')
})
