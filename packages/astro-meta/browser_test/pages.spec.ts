import { readdirSync } from 'node:fs'
import { expect, test } from '@playwright/test'
import { comeBack } from './drive'

// Each adapter's examples, two of each on one page, as `astro build` writes
// them. The page is loaded, left and come back to with a view transition.

const slugs = readdirSync(new URL('../..', import.meta.url))
  .filter((name) => name.startsWith('astro-') && name !== 'astro-meta')
  .map((name) => name.slice('astro-'.length))

for (const slug of slugs)
  test(`${slug} runs without an error and fits a phone`, async ({ page }) => {
    const wrong: string[] = []
    page.on('pageerror', (error) => wrong.push(error.message))
    page.on('console', (message) => {
      // The pictures some examples name do not exist.
      if (/^(error|warning)$/.test(message.type()) && !message.text().startsWith('Failed to load resource')) wrong.push(message.text())
    })
    page.on('response', (response) => {
      if (response.status() >= 400 && /^(script|stylesheet)$/.test(response.request().resourceType())) wrong.push(`no ${response.url()}`)
    })

    await page.goto(`/${slug}/`)
    await comeBack(page)

    await page.setViewportSize({ width: 360, height: 740 })
    const wide = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth)
    if (wide > 0) wrong.push(`the page is ${wide}px wider than the phone`)
    expect(wrong).toEqual([])
  })
