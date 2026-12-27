import { test, expect, type Page } from '@playwright/test'
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

// The guides on disk are what the site has to show, so a new one is tested without a change here.
const guidesDir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../packages/cli/guides')
const guides = fs
  .readdirSync(guidesDir, { withFileTypes: true })
  .filter((entry) => entry.isDirectory())
  .map(({ name: id }) => {
    const text = fs.readFileSync(path.join(guidesDir, id, 'guide.md'), 'utf8')
    const field = (name: string) => new RegExp(`^${name}: *(.*)$`, 'm').exec(text)![1].replace(/^(['"])(.*)\1$/, '$2')
    return { id, title: field('title'), kind: field('kind') }
  })
const layouts = guides.filter(({ kind }) => kind === 'layout')
const rules = guides.filter(({ kind }) => kind === 'rule')

const drawn = 'iframe[data-live="true"]'

/** Whatever is wrong with a page that does not show: errors of its scripts and of React. */
function watchErrors(page: Page) {
  const errors: string[] = []
  page.on('pageerror', (error) => errors.push(error.message))
  page.on('console', (message) => {
    if (message.type() === 'error') errors.push(message.text())
  })
  return errors
}

const sidewaysScroll = (page: Page) =>
  page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth)

const chooseMode = (page: Page, mode: 'light' | 'dark') =>
  page.addInitScript((value) => {
    if (!localStorage.getItem('rfr-theme')) localStorage.setItem('rfr-theme', value)
  }, mode)

// The first visit to a route compiles it, and a screen brings the whole library.
test.describe.configure({ timeout: 120_000 })

test.describe('gallery', () => {
  test('is in the navigation, with a tile for each layout and the rules to read', async ({ page, isMobile }) => {
    await page.goto('/layouts/')
    if (isMobile) await page.getByRole('button', { name: 'Open the menu' }).click()
    const navigation = page.getByRole('navigation', { name: isMobile ? 'Site' : 'Main' })
    await expect(navigation.getByRole('link', { name: 'Layouts', exact: true })).toHaveAttribute('aria-current', isMobile ? 'true' : 'page')
    if (isMobile) await page.getByRole('button', { name: 'Close the menu' }).click()

    await expect(page.locator('main [data-tile]')).toHaveCount(layouts.length)
    const list = page.getByRole('region', { name: 'Arrange a product' })
    for (const { title } of rules) await expect(list.getByRole('link', { name: title, exact: true })).toBeVisible()
  })

  test('draws the screens that are near and lets go of those far away', async ({ page }) => {
    await page.goto('/layouts/')
    const frames = page.locator('main iframe')
    await expect(page.locator(drawn).first()).toBeVisible({ timeout: 60_000 })
    expect(await frames.count()).toBeLessThan(layouts.length)

    // Nothing in them can be reached with the keyboard or by a screen reader.
    expect(await frames.evaluateAll((all) => all.every((frame) => frame.closest('[inert][aria-hidden="true"]')))).toBe(true)

    const tiles = page.locator('main li').filter({ has: page.locator('[data-tile]') })
    await tiles.last().scrollIntoViewIfNeeded()
    await expect(tiles.last().locator(drawn).first()).toBeVisible({ timeout: 60_000 })
    await expect(tiles.first().locator('iframe')).toHaveCount(0)
  })

  test('goes from tile to tile with the arrow keys, and opens one with Enter', async ({ page, isMobile }) => {
    test.skip(isMobile, 'a phone has no arrow keys')
    await page.setViewportSize({ width: 1440, height: 900 })
    await page.goto('/layouts/')
    const tiles = page.locator('main [data-tile]')
    await tiles.first().focus()
    await expect(async () => {
      await page.keyboard.press('ArrowRight')
      await expect(tiles.nth(1)).toBeFocused({ timeout: 500 })
    }).toPass()
    const href = await tiles.nth(1).getAttribute('href')
    await page.keyboard.press('Enter')
    await expect(page).toHaveURL(new RegExp(`${href!.replace(/\/$/, '')}/?$`), { timeout: 60_000 })
  })
})

test.describe('widths and modes', () => {
  test.skip(({ isMobile }) => isMobile, 'the widths are set here')

  for (const mode of ['light', 'dark'] as const) {
    for (const width of [390, 768, 1024, 1440]) {
      test(`${width} px, ${mode}: nothing is wider than the page`, async ({ page }) => {
        await page.setViewportSize({ width, height: 900 })
        await chooseMode(page, mode)
        for (const url of ['/layouts/', `/layouts/${layouts[0].id}/`, `/layouts/${rules[0].id}/`]) {
          await page.goto(url)
          await expect(page.locator('main h1')).toBeVisible()
          expect([url, await sidewaysScroll(page)]).toEqual([url, 0])
          await expect(page.locator('html')).toHaveClass(mode === 'dark' ? /\bdark\b/ : /^(?!.*\bdark\b)/)
        }
      })
    }
  }

  test('the screen in the frame follows the mode of the page', async ({ page }) => {
    await chooseMode(page, 'light')
    await page.goto(`/layouts/${layouts[0].id}/`)
    await expect(page.locator(drawn)).toBeVisible({ timeout: 60_000 })
    const html = page.frameLocator(drawn).locator('html')
    await expect(html).not.toHaveClass(/\bdark\b/)
    await page.evaluate(() => {
      // As another page of the site does it.
      localStorage.setItem('rfr-theme', 'dark')
    })
    await expect(html).toHaveClass(/\bdark\b/)
  })
})

for (const { id, title } of layouts) {
  test(`layout ${id}: its screen is live in every state, and alone in a window`, async ({ page }) => {
    const errors = watchErrors(page)
    await page.goto(`/layouts/${id}/`)
    await expect(page.locator('main h1')).toHaveText(title)
    const stage = page.getByRole('region', { name: 'Live screen' })
    await expect(stage.locator(drawn)).toBeVisible({ timeout: 60_000 })
    const screen = page.frameLocator(`${drawn}[title="${title}, live"]`)

    for (const state of await stage.getByRole('radiogroup', { name: 'State' }).getByRole('radio').all()) {
      await state.click()
      await expect(state).toBeChecked()
      await expect(stage.locator('iframe')).not.toHaveAttribute('inert')
      await expect(screen.locator('body')).not.toBeEmpty()
    }

    const alone = await stage.getByRole('link', { name: /Full window/ }).getAttribute('href')
    await page.goto(alone!)
    await expect(page.locator('html')).toBeVisible()
    // Nothing of the site is around it. A screen may have a main navigation of its own.
    await expect(page.locator('#content')).toHaveCount(0)
    await expect(page.getByRole('heading', { level: 1 }).first()).toBeVisible()
    for (const width of [390, 768, 1440]) {
      await page.setViewportSize({ width, height: 900 })
      expect([width, await sidewaysScroll(page)]).toEqual([width, 0])
    }
    expect(errors).toEqual([])
  })
}

for (const { id, title } of rules) {
  test(`rule ${id}: is a text without a screen`, async ({ page }) => {
    await page.goto(`/layouts/${id}/`)
    await expect(page.locator('main h1')).toHaveText(title)
    await expect(page.getByRole('heading', { level: 2, name: 'The rule' })).toBeVisible()
    await expect(page.locator('main iframe')).toHaveCount(0)
  })
}

test('the frame has the width of the device that is chosen, and the code can be copied', async ({ page, isMobile, context, browserName }) => {
  const { id } = layouts[0]
  await page.goto(`/layouts/${id}/`)
  const stage = page.getByRole('region', { name: 'Live screen' })
  await expect(stage.locator(drawn)).toBeVisible({ timeout: 60_000 })
  const widthInside = () => page.frameLocator(drawn).locator('html').evaluate(() => window.innerWidth)
  await expect.poll(widthInside).toBe(isMobile ? 390 : 1280)
  await stage.getByRole('radio', { name: isMobile ? 'Desktop' : 'Phone' }).click()
  await expect.poll(widthInside).toBe(isMobile ? 1280 : 390)

  // The last one, as the guide may have some code in its text.
  const code = page.getByRole('region', { name: 'Code', exact: true }).last()
  await expect(code).toContainText("'use client'")
  await page.getByRole('radiogroup', { name: 'Platform' }).getByRole('radio', { name: 'Flutter' }).click()
  await expect(code).toContainText('import ')

  if (browserName !== 'chromium') return
  await context.grantPermissions(['clipboard-read', 'clipboard-write'])
  await page.getByRole('button', { name: 'Copy the code' }).last().click()
  const copied = await page.evaluate(() => navigator.clipboard.readText())
  expect(copied).toContain('class ')
})

test('the way around the live screen leads to the guide', async ({ page, isMobile }) => {
  test.skip(isMobile, 'a phone has no Tab key')
  await page.goto(`/layouts/${layouts[0].id}/`)
  const skip = page.getByRole('link', { name: 'Skip the live screen' })
  await skip.focus()
  await expect(skip).toBeInViewport()
  await page.keyboard.press('Enter')
  await expect(page.locator('#guide')).toBeFocused()
})
