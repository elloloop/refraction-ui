import { test, expect, type Page } from '@playwright/test'

// The Astro DatePicker in a real browser: a date is typed, or chosen in our
// calendar with the keyboard, a mouse or a finger, and sent with a form.

// Saturday 17 October 2026, mid-afternoon, on the reader's clock.
const SATURDAY = new Date(2026, 9, 17, 15, 0)

const calendar = (page: Page) => page.getByRole('dialog', { name: 'Choose date' })
const day = (page: Page, name: string) => calendar(page).getByRole('gridcell', { name })

test.beforeEach(async ({ page }) => {
  await page.clock.setFixedTime(SATURDAY)
  // So that places are measured at rest.
  await page.emulateMedia({ reducedMotion: 'reduce' })
  await page.goto('/field')
  await expect(page.locator('div[data-rfr-datepicker-init]')).toHaveCount(5)
})

test('a date is chosen with the keyboard alone', async ({ page }) => {
  const due = page.getByLabel('Due date')
  await due.focus()
  await page.keyboard.press('ArrowDown')
  await expect(day(page, 'Saturday, October 17, 2026')).toBeFocused()
  await page.keyboard.press('PageDown')
  await page.keyboard.press('ArrowRight')
  await expect(day(page, 'Wednesday, November 18, 2026')).toBeFocused()
  await page.keyboard.press('Enter')
  await expect(calendar(page)).toBeHidden()
  await expect(due).toBeFocused()
  await expect(due).toHaveValue('11/18/2026')
  await expect(page.locator('#changes')).toHaveText('2026-11-18')
})

test('a click opens the calendar under the field, which can still be typed in', async ({ page }) => {
  const due = page.getByLabel('Due date')
  await due.click()
  await expect(due).toBeFocused()
  const field = (await due.boundingBox())!
  const surface = (await calendar(page).boundingBox())!
  expect(surface.x).toBeCloseTo(field.x, 0)
  expect(surface.y - field.y - field.height).toBeCloseTo(4, 0)

  await page.keyboard.type('24 dec')
  await expect(calendar(page)).toContainText('December 2026')
  await page.keyboard.press('Enter')
  await expect(calendar(page)).toBeHidden()
  await expect(due).toHaveValue('12/24/2026')

  // A press outside closes it too.
  await due.click()
  await page.getByRole('heading').click()
  await expect(calendar(page)).toBeHidden()
  await expect(page.locator('#changes')).toHaveText('2026-12-24')
})

test('it opens above a field at the bottom of the window', async ({ page }) => {
  await page.setViewportSize({ width: 800, height: 520 })
  const meeting = page.getByLabel('Meeting')
  await meeting.evaluate((el) => el.scrollIntoView({ block: 'end' }))
  await meeting.click()
  const field = (await meeting.boundingBox())!
  const surface = (await calendar(page).boundingBox())!
  expect(field.y - surface.y - surface.height).toBeCloseTo(4, 0)
  expect(surface.y).toBeGreaterThanOrEqual(0)
})

test('in a modal dialog it is on top, and Escape closes one of the two', async ({ page }) => {
  await page.getByRole('button', { name: 'Open the dialog' }).click()
  const inside = page.getByLabel('First day')
  await inside.click()
  await day(page, 'Tuesday, October 20, 2026').click()
  await expect(inside).toHaveValue('10/20/2026')
  await page.keyboard.press('ArrowDown')
  await expect(calendar(page)).toBeVisible()
  await page.keyboard.press('Escape')
  await expect(calendar(page)).toBeHidden()
  await expect(inside).toBeVisible()
  await page.keyboard.press('Escape')
  await expect(inside).toBeHidden()
})

test('the form sends ISO dates, and resets to the first ones', async ({ page }) => {
  await page.getByLabel('Due date').fill('10/20/2026')
  await page.getByLabel('Meeting').click()
  const time = calendar(page).getByLabel('Time')
  await time.fill('9.15')
  await time.press('Enter')
  await expect(page.getByLabel('Meeting')).toHaveValue('10/01/2026 9:15 AM')
  await page.getByRole('button', { name: 'Send' }).click()
  await expect(page.locator('#sent')).toHaveText('due=2026-10-20 window= meeting=2026-10-01T09:15 entrega=2026-10-12')

  await page.getByRole('button', { name: 'Reset' }).click()
  await expect(page.getByLabel('Due date')).toHaveValue('')
  await expect(page.getByLabel('Meeting')).toHaveValue('10/01/2026 2:30 PM')
  await page.getByRole('button', { name: 'Send' }).click()
  await expect(page.locator('#sent')).toHaveText('due= window= meeting=2026-10-01T14:30 entrega=2026-10-12')
})

test('a date outside the range is rejected in words, and holds the form back', async ({ page }) => {
  const field = page.getByLabel('Delivery window')
  await field.click()
  await expect(day(page, 'Saturday, October 17, 2026')).toBeDisabled()
  await expect(day(page, 'Sunday, October 18, 2026')).toBeEnabled()
  await field.fill('11/05/2026')
  await page.keyboard.press('Escape')
  await page.getByRole('button', { name: 'Send' }).click()
  await expect(field).toHaveAttribute('aria-invalid', 'true')
  await expect(field).toHaveAccessibleDescription('Choose a date between 10/18/2026 and 10/31/2026.')
  await expect(page.locator('#sent')).toHaveText('')
})

test('it speaks the given language', async ({ page }) => {
  const entrega = page.getByLabel('Fecha de entrega')
  await expect(entrega).toHaveValue('12/10/2026')
  await entrega.click()
  const dialog = page.getByRole('dialog', { name: 'Elegir fecha' })
  await expect(dialog).toContainText('octubre de 2026')
  await expect(dialog.getByRole('columnheader').first()).toHaveAccessibleName('lunes')
  await dialog.getByRole('button', { name: 'Mañana' }).click()
  await expect(entrega).toHaveValue('18/10/2026')
})

test.describe('in a German browser', () => {
  test.use({ locale: 'de-DE' })

  test('dates are read and written as there', async ({ page }) => {
    const due = page.getByLabel('Due date')
    await expect(due).toHaveAttribute('placeholder', 'TT.MM.JJJJ')
    await due.fill('3.11.')
    await due.blur()
    await expect(due).toHaveValue('03.11.2026')
    await due.click()
    await expect(calendar(page).getByRole('columnheader').first()).toHaveAccessibleName('Montag')
  })
})

test.describe('with a finger', () => {
  test.use({ hasTouch: true })

  test('the first tap opens the calendar without the keyboard, the second one types', async ({ page }) => {
    const due = page.getByLabel('Due date')
    await due.tap()
    await expect(day(page, 'Saturday, October 17, 2026')).toBeFocused()
    await due.tap()
    await expect(due).toBeFocused()
    await day(page, 'Tuesday, October 20, 2026').tap()
    await expect(due).toHaveValue('10/20/2026')
    await expect(due).not.toBeFocused()
  })
})
