import { test, expect, type Locator, type Page } from '@playwright/test'

// Behaviour of the Combobox docs examples in a real browser: where the list
// opens, what moves with it and what does not, and scrolling inside it. The
// page's pixels are covered by components.spec.ts.

const GAP = 4

// In dev the first interaction can land before hydration and be a no-op.
// Retry the action until the expected end state holds; the assertion itself
// is never relaxed.
async function retryUntil(action: () => Promise<void>, assertion: () => Promise<void>) {
  await expect(async () => {
    await action()
    await assertion()
  }).toPass({ timeout: 15_000 })
}

async function rect(locator: Locator) {
  const box = await locator.boundingBox()
  if (!box) throw new Error('element has no box')
  return { ...box, right: box.x + box.width, bottom: box.y + box.height }
}

const listbox = (page: Page) => page.getByRole('listbox')
/** The bordered box around the open list. */
const popup = (page: Page) => listbox(page).locator('..')
const highlighted = (page: Page) => page.locator('[role="option"][data-highlighted]')

/** The three examples: what opens the list, and what the list hangs from. */
const examples = {
  options: (page: Page) => {
    const trigger = page.getByRole('combobox').nth(0)
    return { opener: trigger, anchor: trigger }
  },
  field: (page: Page) => {
    const field = page.getByRole('combobox', { name: 'Topic' })
    return { opener: field, anchor: field.locator('..') }
  },
  composed: (page: Page) => {
    const trigger = page.getByRole('combobox').nth(2)
    return { opener: trigger, anchor: trigger }
  },
}
type Example = keyof typeof examples

const pageState = (page: Page) =>
  page.evaluate(() => ({
    scrollY: window.scrollY,
    height: document.documentElement.scrollHeight,
    width: document.documentElement.scrollWidth,
  }))

/**
 * Scroll the page until `anchor` is `top` px under the top of the viewport.
 * Late layout above it, such as a wrapped line after a resize, can move it
 * again, so scroll once more until it holds.
 */
async function scrollAnchorTo(page: Page, anchor: Locator, top: number) {
  await expect(async () => {
    await anchor.evaluate((element, y) => {
      window.scrollBy({ top: element.getBoundingClientRect().top - y, behavior: 'instant' })
    }, top)
    expect(Math.abs((await rect(anchor)).y - top)).toBeLessThan(1)
  }).toPass({ timeout: 5_000 })
}

/** Leave `anchor` where it is, with 60 px of viewport from its top down. */
async function leaveNoRoomBelow(page: Page, anchor: Locator) {
  await scrollAnchorTo(page, anchor, 300)
  await page.setViewportSize({ width: page.viewportSize()!.width, height: 360 })
  await expect.poll(async () => Math.abs((await rect(anchor)).y - 300)).toBeLessThan(1)
}

/** The list is `GAP` px from its anchor, as wide or wider, and in the viewport. */
async function expectNextTo(page: Page, anchor: Locator, side: 'top' | 'bottom') {
  await expect(popup(page)).toHaveAttribute('data-side', side)
  await expect(async () => {
    const list = await rect(popup(page))
    const box = await rect(anchor)
    expect(side === 'bottom' ? list.y - box.bottom : box.y - list.bottom).toBeCloseTo(GAP, 0)
    expect(list.x).toBeCloseTo(box.x, 0)
    expect(list.width).toBeGreaterThanOrEqual(box.width - 0.5)
    const { width, height } = page.viewportSize()!
    expect(list.y).toBeGreaterThanOrEqual(0)
    expect(list.bottom).toBeLessThanOrEqual(height)
    expect(list.right).toBeLessThanOrEqual(width)
  }).toPass({ timeout: 5_000 })
}

test.describe('combobox', () => {
  let consoleErrors: string[]

  test.beforeEach(async ({ page }) => {
    consoleErrors = []
    page.on('console', (message) => {
      if (message.type() === 'error') consoleErrors.push(message.text())
    })
    page.on('pageerror', (error) => consoleErrors.push(error.message))
    await page.goto('/components/combobox')
    await page.waitForLoadState('networkidle')
    const { opener } = examples.options(page)
    await retryUntil(
      () => opener.click(),
      () => expect(listbox(page)).toBeVisible({ timeout: 1_000 }),
    )
    await page.keyboard.press('Escape')
    await expect(listbox(page)).toHaveCount(0)
    // The code samples change the page's height when their colours are ready.
    await expect(page.locator('[data-highlighted="pending"]')).toHaveCount(0)
  })

  test.afterEach(() => {
    expect(consoleErrors).toEqual([])
  })

  for (const name of Object.keys(examples) as Example[]) {
    test(`${name}: opens under its anchor and moves nothing on the page`, async ({ page }) => {
      const { opener, anchor } = examples[name](page)
      await scrollAnchorTo(page, anchor, 100)
      const before = { page: await pageState(page), anchor: await rect(anchor) }
      await opener.click()
      await expectNextTo(page, anchor, 'bottom')
      expect({ page: await pageState(page), anchor: await rect(anchor) }).toEqual(before)
    })

    test(`${name}: opens above when there is no room below`, async ({ page }) => {
      const { opener, anchor } = examples[name](page)
      await leaveNoRoomBelow(page, anchor)
      const before = await pageState(page)
      await opener.click()
      await expectNextTo(page, anchor, 'top')
      expect(await pageState(page)).toEqual(before)
    })

    test(`${name}: follows its anchor when the page scrolls`, async ({ page }) => {
      const { opener, anchor } = examples[name](page)
      await scrollAnchorTo(page, anchor, 200)
      await opener.click()
      await expectNextTo(page, anchor, 'bottom')
      await scrollAnchorTo(page, anchor, 90)
      await expectNextTo(page, anchor, 'bottom')
    })
  }

  test('without a portal, finds its anchor inside a transformed ancestor', async ({ page }) => {
    const { opener, anchor } = examples.composed(page)
    await anchor.evaluate((element) => {
      element.parentElement!.style.transform = 'translate(10px, 6px)'
    })
    await scrollAnchorTo(page, anchor, 100)
    await opener.click()
    await expectNextTo(page, anchor, 'bottom')
    await page.keyboard.press('Escape')
    await leaveNoRoomBelow(page, anchor)
    await opener.click()
    await expectNextTo(page, anchor, 'top')
  })

  test('follows its anchor when content above it changes height', async ({ page }) => {
    const { opener, anchor } = examples.field(page)
    await scrollAnchorTo(page, anchor, 100)
    await opener.click()
    await expectNextTo(page, anchor, 'bottom')
    const { y } = await rect(anchor)
    await page.getByRole('heading', { name: 'Field to type in' }).evaluate((heading) => {
      // Chrome would scroll the page by the same amount and hide the change.
      document.documentElement.style.overflowAnchor = 'none'
      heading.style.paddingTop = '60px'
    })
    await expect.poll(async () => (await rect(anchor)).y).toBeGreaterThan(y + 50)
    await expectNextTo(page, anchor, 'bottom')
  })

  test('follows its anchor when the window changes size', async ({ page }) => {
    const { opener, anchor } = examples.field(page)
    await scrollAnchorTo(page, anchor, 100)
    await opener.click()
    await expectNextTo(page, anchor, 'bottom')
    const { width, height } = page.viewportSize()!
    await page.setViewportSize({ width: width - 40, height: height - 40 })
    await scrollAnchorTo(page, anchor, 100)
    await expectNextTo(page, anchor, 'bottom')
  })

  test('the list shrinks to the room there is, and its last option can be reached', async ({ page }) => {
    const { opener, anchor } = examples.field(page)
    await page.setViewportSize({ width: page.viewportSize()!.width, height: 260 })
    await scrollAnchorTo(page, anchor, 90)
    await opener.click()
    await expectNextTo(page, anchor, 'bottom')
    await page.keyboard.press('End')
    await expect(highlighted(page)).toContainText('Weaving')
    const option = await rect(highlighted(page))
    expect(option.bottom).toBeLessThanOrEqual((await rect(popup(page))).bottom)
  })

  test('the keys scroll the list, never the page, even with the pointer over it', async ({ page }) => {
    const { opener, anchor } = examples.field(page)
    await scrollAnchorTo(page, anchor, 100)
    await opener.click()
    await expectNextTo(page, anchor, 'bottom')
    const list = await rect(listbox(page))
    await page.mouse.move(list.x + 20, list.y + 60)
    const before = await pageState(page)

    const count = await page.getByRole('option').count()
    await page.keyboard.press('Home')
    for (let index = 0; index < count; index++) {
      const option = page.getByRole('option').nth(index)
      await expect(option).toHaveAttribute('data-highlighted', '')
      const box = await rect(option)
      expect(box.y).toBeGreaterThanOrEqual(list.y - 0.5)
      expect(box.bottom).toBeLessThanOrEqual(list.bottom + 0.5)
      await page.keyboard.press('ArrowDown')
    }
    // Past the last one, back at the first.
    await expect(page.getByRole('option').first()).toHaveAttribute('data-highlighted', '')
    expect(await listbox(page).evaluate((element) => element.scrollTop)).toBeLessThan(5)
    expect(await pageState(page)).toEqual(before)
  })

  test('pointing at an option highlights it without scrolling the list', async ({ page }) => {
    const { opener, anchor } = examples.field(page)
    await scrollAnchorTo(page, anchor, 100)
    await opener.click()
    await expectNextTo(page, anchor, 'bottom')
    // Half of an option at the bottom edge.
    await listbox(page).evaluate((element) => {
      element.scrollTop = 20
    })
    const list = await rect(listbox(page))
    await page.mouse.move(list.x + 20, list.bottom - 40)
    await page.mouse.move(list.x + 20, list.bottom - 3)
    await expect
      .poll(async () => (await rect(highlighted(page))).bottom)
      .toBeGreaterThan(list.bottom)
    expect(await listbox(page).evaluate((element) => element.scrollTop)).toBe(20)
  })

  test('a field: type, see the match, choose, and leave without a choice', async ({ page }) => {
    const { opener: field, anchor } = examples.field(page)
    const selected = anchor.locator('xpath=following-sibling::p')
    await field.click()
    await expect(field).toHaveValue('')
    await field.pressSequentially('GRA')
    await expect(page.getByRole('option')).toHaveText(['Photography112'])
    await expect(page.locator('mark')).toHaveText(['gra'])
    await field.press('Enter')
    await expect(listbox(page)).toHaveCount(0)
    await expect(field).toBeFocused()
    await expect(field).toHaveValue('Photography')
    await expect(selected).toHaveText('Selected: photography')

    // Typing right away replaces the label. Leaving brings it back.
    await field.pressSequentially('zz')
    await expect(field).toHaveValue('zz')
    await expect(popup(page)).toHaveText('No topic matches.')
    await field.press('Tab')
    await expect(listbox(page)).toHaveCount(0)
    await expect(field).not.toBeFocused()
    await expect(field).toHaveValue('Photography')

    await field.click()
    await field.pressSequentially('sail')
    await page.getByRole('heading', { name: 'Field to type in' }).click()
    await expect(listbox(page)).toHaveCount(0)
    await expect(field).toHaveValue('Photography')

    await field.click()
    await page.getByRole('option', { name: 'Music' }).click()
    await expect(listbox(page)).toHaveCount(0)
    await expect(field).toHaveValue('Music')
    await expect(selected).toHaveText('Selected: music')
  })

  test('the chevron opens and closes a field', async ({ page }) => {
    const { opener: field, anchor } = examples.field(page)
    // The icon lets a press through to the field, so press where it is drawn.
    const pressChevron = async () => {
      await anchor.scrollIntoViewIfNeeded()
      const box = (await anchor.locator('svg').boundingBox())!
      await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2)
    }
    await pressChevron()
    await expect(listbox(page)).toBeVisible()
    await expect(field).toBeFocused()
    await pressChevron()
    await expect(listbox(page)).toHaveCount(0)
    await expect(field).toBeFocused()
  })
})
