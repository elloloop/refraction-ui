import { comeBack, drive, expect, type Copies } from './drive'

drive('dialog', 'opens, keeps the focus, closes and gives the focus back', async ({ page, one, two, heard }) => {
  const trigger = one.getByRole('button', { name: 'Delete project' })
  await trigger.focus()
  await page.keyboard.press('Enter')
  const dialog = page.getByRole('dialog', { name: 'Delete this project?' })
  await expect(dialog).toHaveCount(1)
  await expect(dialog).toHaveAccessibleDescription('Its files go with it.')
  await expect(trigger).toHaveAttribute('aria-expanded', 'true')
  await expect(two.getByRole('button', { name: 'Delete project' })).toHaveAttribute('aria-expanded', 'false')
  for (const _ of 'four') {
    await page.keyboard.press('Tab')
    await expect(dialog.locator(':focus')).toHaveCount(1)
  }
  await page.keyboard.press('Escape')
  await expect(dialog).toHaveCount(0)
  await expect(trigger).toBeFocused()
  expect(await heard()).toEqual([['rfr-dialog-change', { open: true }], ['rfr-dialog-change', { open: false }]])

  await two.getByRole('button', { name: 'Delete project' }).click()
  await dialog.getByRole('button', { name: 'Keep it' }).click()
  await expect(dialog).toHaveCount(0)
  await two.getByRole('button', { name: 'Delete project' }).click()
  // Beside the dialog.
  await page.mouse.click(5, 5)
  await expect(dialog).toHaveCount(0)
}, { example: 'closed', events: ['rfr-dialog-change'] })

drive('dialog', 'keeps the page behind it still, and stays above an on-screen keyboard', async ({ page, one }) => {
  const overflow = () => page.evaluate(() => document.body.style.overflow)
  await one.getByRole('button', { name: 'Delete project' }).click()
  const dialog = page.getByRole('dialog')
  await expect(dialog).toBeVisible()
  expect(await overflow()).toBe('hidden')
  /** What the browser says once a keyboard covers all but the top of the window. */
  const see = (height?: number) =>
    page.evaluate((seen) => {
      const area = window.visualViewport!
      if (seen === undefined) Reflect.deleteProperty(area, 'height')
      else Object.defineProperty(area, 'height', { value: seen, configurable: true })
      area.dispatchEvent(new Event('resize'))
    }, height)
  await see(320)
  const box = (await dialog.boundingBox())!
  expect(box.y).toBeGreaterThanOrEqual(0)
  expect(box.y + box.height).toBeLessThanOrEqual(320)
  await see()
  await expect(dialog).toHaveCSS('margin-top', '0px')
  await page.keyboard.press('Escape')
  await expect(dialog).toHaveCount(0)
  expect(await overflow()).toBe('')
}, { example: 'closed' })

drive('sheet', 'opens on its panel, closes in every way and is dragged away', async ({ page, one, two, heard }) => {
  const trigger = one.getByRole('button', { name: 'Edit team' })
  await trigger.focus()
  await page.keyboard.press('Enter')
  const sheet = page.getByRole('dialog', { name: 'Edit team' })
  await expect(sheet).toBeFocused()
  await expect(sheet).toHaveAccessibleDescription('Everyone can see this.')
  await page.keyboard.press('Escape')
  await expect(sheet).toHaveCount(0)
  await expect(trigger).toBeFocused()
  expect(await heard()).toEqual([['rfr-sheet-change', { open: true }], ['rfr-sheet-change', { open: false }]])

  const open = async () => {
    await two.getByRole('button', { name: 'Edit team' }).click()
    await expect(sheet).toHaveCount(1)
    await sheet.evaluate((panel) => Promise.all(panel.getAnimations().map((animation) => animation.finished)))
  }
  await open()
  await sheet.getByRole('button', { name: 'Cancel' }).click()
  await expect(sheet).toHaveCount(0)
  await open()
  await page.mouse.click(5, 5)
  await expect(sheet).toHaveCount(0)
  await open()
  const box = (await sheet.boundingBox())!
  const x = box.x + box.width / 2
  await page.mouse.move(x, box.y + 8)
  await page.mouse.down()
  await page.mouse.move(x, box.y + 8 + box.height / 2, { steps: 5 })
  await page.mouse.up()
  await expect(sheet).toHaveCount(0)
}, { example: 'closed', events: ['rfr-sheet-change'] })

/** Opens the panel of one copy with the keyboard and that of the other with the mouse. */
async function closesInEveryWay({ page, one, two }: Copies, name: string, role: 'dialog' | 'menu') {
  const panel = (copy: typeof one) => copy.getByRole(role)
  const trigger = one.getByRole('button', { name })
  await trigger.focus()
  await page.keyboard.press('Enter')
  await expect(panel(one)).toBeVisible()
  await expect(panel(two)).toBeHidden()
  await expect(trigger).toHaveAttribute('aria-expanded', 'true')
  await page.keyboard.press('Escape')
  await expect(panel(one)).toBeHidden()
  await expect(trigger).toBeFocused()
  await expect(trigger).toHaveAttribute('aria-expanded', 'false')

  await two.getByRole('button', { name }).click()
  await expect(panel(two)).toBeVisible()
  await page.mouse.click(1000, 5)
  await expect(panel(two)).toBeHidden()
}

drive('popover', 'opens, closes and gives the focus back', async (copies) => {
  await closesInEveryWay(copies, 'Share', 'dialog')
  const { one, page } = copies
  await one.getByRole('button', { name: 'Share' }).click()
  const [trigger, panel] = [await one.getByRole('button', { name: 'Share' }).boundingBox(), await one.getByRole('dialog').boundingBox()]
  expect(Math.abs(panel!.y - (trigger!.y + trigger!.height))).toBeLessThan(16)
  await expect(one.getByRole('button', { name: 'Done' })).toBeFocused()
  await one.getByRole('button', { name: 'Done' }).click()
  await expect(one.getByRole('dialog')).toBeHidden()
  await expect(page.locator(':focus')).toHaveText('Share')
}, { example: 'closed' })

drive('popover', 'stays at a press outside, in line with its trigger, and leaves the focus alone', async ({ page, one }) => {
  const trigger = one.getByRole('button', { name: 'Notes' })
  const panel = one.getByRole('dialog', { name: 'Notes' })
  await trigger.click()
  await expect(trigger).toBeFocused()
  await panel.evaluate((element) => Promise.all(element.getAnimations().map((animation) => animation.finished)))
  const [from, box] = [(await trigger.boundingBox())!, (await panel.boundingBox())!]
  expect(Math.round(box.x - from.x)).toBe(0)
  expect(Math.round(box.y - (from.y + from.height))).toBe(20)
  await page.mouse.click(1000, 5)
  await expect(panel).toBeVisible()
  await panel.getByRole('button', { name: 'Hide' }).click()
  await expect(panel).toBeHidden()
  await expect(trigger).not.toBeFocused()
}, { example: 'closedStaying' })

drive('popover', 'is a sheet on a phone, opened by the button inside its trigger', async ({ page, one }) => {
  const trigger = one.getByRole('button', { name: 'Filter' })
  const panel = one.getByRole('dialog', { name: 'Filter' })
  const below = async () => (await panel.boundingBox())!.y - (await trigger.boundingBox())!.y
  await trigger.click()
  await expect(one.getByRole('textbox', { name: 'Owner' })).toBeFocused()
  expect(await below()).toBeLessThan(80)

  // The window gets narrow while it is open, and wide again.
  const { width, height } = page.viewportSize()!
  await page.setViewportSize({ width: 390, height: 800 })
  await expect.poll(async () => {
    const box = (await panel.boundingBox())!
    return [box.x, box.width, Math.round(box.y + box.height)]
  }).toEqual([0, 390, 800])
  await page.setViewportSize({ width, height })
  await expect.poll(below).toBeLessThan(80)
  await page.keyboard.press('Escape')
  await expect(panel).toBeHidden()
  await expect(trigger).toBeFocused()
}, { example: 'closedSheet' })

drive('dropdown-menu', 'opens, moves through its items with the arrow keys and closes', async (copies) => {
  await closesInEveryWay(copies, 'Actions', 'menu')
  const { page, one } = copies
  const item = (name: string) => one.getByRole('menuitem', { name })
  await one.getByRole('button', { name: 'Actions' }).focus()
  await page.keyboard.press('Enter')
  await expect(item('Rename')).toBeFocused()
  await page.keyboard.press('ArrowDown')
  // Over the one that cannot be chosen.
  await expect(item('Archive')).toBeFocused()
  await page.keyboard.press('ArrowDown')
  await expect(item('Rename')).toBeFocused()
  await page.keyboard.press('End')
  await page.keyboard.press('Enter')
  await expect(one.getByRole('menu')).toBeHidden()
  await expect(one.getByRole('button', { name: 'Actions' })).toBeFocused()
  // A choice that moves the focus itself keeps it there.
  await one.getByRole('menuitem', { name: 'Rename', includeHidden: true }).evaluate((el) => {
    const field = document.body.appendChild(document.createElement('input'))
    field.id = 'opened-by-a-choice'
    el.addEventListener('click', () => field.focus())
  })
  await one.getByRole('button', { name: 'Actions' }).click()
  await item('Rename').click()
  await expect(one.getByRole('menu')).toBeHidden()
  await expect(page.locator('#opened-by-a-choice')).toBeFocused()
}, { example: 'closed' })

drive('dropdown-menu', 'highlights no item for a pointer, and finds one by its first letters', async ({ page, one }) => {
  const item = (name: string) => one.getByRole('menuitem', { name })
  await one.getByRole('button', { name: 'Actions' }).click()
  await expect(one.getByRole('menu')).toBeFocused()
  await page.keyboard.press('ArrowDown')
  await expect(item('Rename')).toBeFocused()
  await page.keyboard.press('a')
  await expect(item('Archive')).toBeFocused()
}, { example: 'closed' })

drive('tooltip', 'shows while the pointer or the focus is there', async ({ page, one, two }) => {
  const tip = (copy: typeof one) => copy.getByRole('tooltip')
  await page.mouse.move(1000, 5)
  await one.getByRole('button').hover()
  await expect(tip(one)).toBeVisible()
  await expect(tip(two)).toBeHidden()
  await page.mouse.move(1000, 5)
  await expect(tip(one)).toBeHidden()
  await two.getByRole('button').focus()
  await expect(tip(two)).toBeVisible()
  await expect(two.getByRole('button')).toHaveAccessibleDescription('Archive conversation')
  await page.keyboard.press('Escape')
  await expect(tip(two)).toBeHidden()

  // The pointer alone shows this one: the focus is still on the other button.
  await one.getByRole('button').hover()
  await expect(tip(one)).toBeVisible()
  await page.keyboard.press('Escape')
  await expect(tip(one)).toBeHidden()
}, { example: 'closed' })

drive('feedback-dialog', 'opens, takes feedback and closes', async ({ page, one }) => {
  const dialog = page.getByRole('dialog')
  await one.getByRole('button', { name: 'Tell us' }).click()
  await expect(dialog).toHaveCount(1)
  const comment = dialog.getByRole('textbox', { name: 'Feedback comment' })
  await expect(comment).toBeFocused()
  await comment.fill('The bread was warm.')
  const submit = dialog.getByRole('button', { name: 'Submit' })
  await page.keyboard.press('Shift+Tab')
  await expect(submit).toBeFocused()
  await page.keyboard.press('Tab')
  await expect(comment).toBeFocused()
  await page.keyboard.press('Escape')
  await expect(dialog).toHaveCount(0)
  await expect(one.getByRole('button', { name: 'Tell us' })).toBeFocused()

  await page.keyboard.press('Enter')
  await dialog.getByRole('button', { name: 'Cancel' }).click()
  await expect(dialog).toHaveCount(0)
  await expect(one.getByRole('button', { name: 'Tell us' })).toBeFocused()

  await page.keyboard.press('Enter')
  await page.mouse.click(5, 5)
  await expect(dialog).toHaveCount(0)

  await one.getByRole('button', { name: 'Tell us' }).press('Enter')
  await expect(comment).toHaveValue('The bread was warm.')
  await submit.press('Enter')
  await expect(dialog.getByRole('button', { name: 'Close' })).toBeFocused()
  await page.keyboard.press('Tab')
  await expect(dialog.getByRole('button', { name: 'Close' })).toBeFocused()
  await page.keyboard.press('Enter')
  await expect(dialog).toHaveCount(0)
  await expect(one.getByRole('button', { name: 'Tell us' })).toBeFocused()
}, { example: 'closed' })

drive('feedback-dialog', 'says when it was not sent, and keeps what was written', async ({ page, one }) => {
  const dialog = page.getByRole('dialog')
  // Offline once, then slow and refused, then sent.
  await page.evaluate(() => {
    let tries = 0
    document.addEventListener('submit', (event) => {
      tries += 1
      if (tries === 1) event.preventDefault()
      else {
        const isSent = tries > 2
        const { waitUntil } = event as unknown as CustomEvent & { waitUntil: (sending: Promise<unknown>) => void }
        waitUntil(new Promise<void>((resolve, reject) => {
          Object.assign(window, { answer: isSent ? resolve : () => reject(new Error('refused')) })
        }))
      }
    })
  })
  const answer = () => page.evaluate(() => (window as unknown as { answer: () => void }).answer())
  await one.getByRole('button', { name: 'Tell us' }).click()
  const comment = dialog.getByRole('textbox', { name: 'Feedback comment' })
  await comment.fill('The bread was warm.')
  const alert = dialog.getByRole('alert')
  await expect(alert).toHaveCount(0)
  const submit = dialog.getByRole('button', { name: 'Submit', exact: true })
  await submit.press('Enter')
  await expect(alert).toHaveText('Your feedback could not be sent. Please try again.')
  await expect(submit).toBeFocused()

  await submit.press('Enter')
  await expect(dialog.getByRole('button', { name: 'Submitting...' })).toBeDisabled()
  await expect(alert).toHaveCount(0)
  await answer()
  await expect(alert).toHaveCount(1)
  await expect(comment).toHaveValue('The bread was warm.')
  await expect(submit).toBeFocused()

  await submit.press('Enter')
  await answer()
  await expect(dialog.getByRole('button', { name: 'Close' })).toBeFocused()
}, { example: 'closed' })

drive('select', 'opens, is typed in, and keeps what is chosen', async ({ page, one, two }) => {
  const field = one.getByRole('combobox', { name: 'Role' })
  await field.focus()
  await page.keyboard.press('Enter')
  const list = page.getByRole('listbox')
  await expect(list).toHaveCount(1)
  await page.keyboard.press('ArrowUp')
  await page.keyboard.press('Enter')
  await expect(list).toHaveCount(0)
  await expect(field).toHaveText('Viewer')
  await expect(field).toBeFocused()
  await expect(two.getByRole('combobox')).toHaveText('Editor of all pages')

  await two.getByRole('combobox').click()
  await expect(list.getByRole('option', { name: 'Owner' })).toHaveAttribute('aria-disabled', 'true')
  await page.keyboard.press('Escape')
  await expect(list).toHaveCount(0)
}, { example: 'chosen' })

drive('select', 'opens at its last option with the up arrow', async ({ page, one }) => {
  const field = one.getByRole('combobox', { name: 'Role' }).first()
  await field.focus()
  await page.keyboard.press('ArrowUp')
  await expect(page.getByRole('option', { name: 'Editor of all pages' })).toBeFocused()
  await page.keyboard.press('Escape')
  await page.keyboard.press('ArrowDown')
  await expect(page.getByRole('option', { name: 'Viewer' })).toBeFocused()
}, { example: 'placeholders' })

for (const [slug, chosen, next, key] of [
  ['language-selector', 'Français', 'हिन्दी', 'ArrowDown'],
  ['version-selector', 'v1', 'v2', 'ArrowUp'],
])
  drive(slug, 'opens and keeps what is chosen', async ({ page, one, two }) => {
    const [field, other] = [one, two].map((copy) => copy.getByRole('combobox').first())
    await expect(field).toContainText(chosen)
    await field.focus()
    await page.keyboard.press('Enter')
    await expect(field).toHaveAttribute('aria-expanded', 'true')
    await page.keyboard.press(key)
    await page.keyboard.press('Enter')
    await expect(field).toHaveAttribute('aria-expanded', 'false')
    await expect(field).toContainText(next)
    await expect(other).toContainText(chosen)
    await other.click()
    await expect(other).toHaveAttribute('aria-expanded', 'true')
    await page.keyboard.press('Escape')
    await expect(other).toHaveAttribute('aria-expanded', 'false')
  })

drive('mobile-nav', 'opens and closes', async ({ page, one, two, heard }) => {
  const trigger = one.getByRole('button')
  await expect(one.getByRole('menuitem', { name: 'Classes' })).toBeVisible()
  await trigger.click()
  await expect(one.getByRole('menuitem', { name: 'Classes' })).toBeHidden()
  await expect(trigger).toHaveAttribute('aria-expanded', 'false')
  await expect(two.getByRole('menuitem', { name: 'Classes' })).toBeVisible()
  await trigger.press('Enter')
  await page.keyboard.press('Escape')
  await expect(one.getByRole('menuitem', { name: 'Classes' })).toBeHidden()
  await expect(trigger).toBeFocused()
  expect((await heard()).map(([, detail]) => (detail as { open: boolean }).open)).toEqual([false, true, false])
}, { events: ['rfr-mobile-nav-change'] })

drive('mobile-nav', 'is walked with the arrow keys', async ({ page, one }) => {
  const items = one.getByRole('menuitem')
  await one.getByRole('button').focus()
  await page.keyboard.press('ArrowDown')
  await expect(items.first()).toBeFocused()
  await page.keyboard.press('ArrowUp')
  await expect(items.last()).toBeFocused()
  await page.keyboard.press('Home')
  await expect(items.first()).toBeFocused()
  await page.keyboard.press('ArrowDown')
  await expect(items.nth(1)).toBeFocused()
})

drive('navbar', 'keeps its links in a menu on a phone', async ({ page, one, two }) => {
  await page.setViewportSize({ width: 390, height: 740 })
  const button = one.getByRole('button', { name: 'All pages' })
  const link = one.getByRole('link', { name: 'Guides' })
  await expect(link).toBeHidden()
  await button.press('Enter')
  await expect(button).toHaveAttribute('aria-expanded', 'true')
  await expect(link).toBeVisible()
  await expect(two.getByRole('link', { name: 'Guides' })).toBeHidden()
  const box = (await link.boundingBox())!
  expect(box.height).toBeGreaterThanOrEqual(44)
  expect(box.width).toBeGreaterThan(300)
  await page.keyboard.press('Tab')
  await expect(one.getByRole('link', { name: 'Trips' })).toBeFocused()
  await page.keyboard.press('Escape')
  await expect(link).toBeHidden()
  await expect(button).toBeFocused()
  await button.click()
  // The bar of the second copy lies over the menu of the first.
  await link.press('Enter')
  await expect(link).toBeHidden()
  await button.click()
  // Below the menu.
  await page.mouse.click(200, 700)
  await expect(link).toBeHidden()
  await page.setViewportSize({ width: 1280, height: 740 })
  await expect(link).toBeVisible()
  await expect(button).toBeHidden()
}, { example: 'menu' })

drive('command', 'narrows its list, moves through it and tells what is chosen', async ({ page, one, two, heard }) => {
  const field = one.getByRole('searchbox')
  const option = (name: string) => one.getByRole('option', { name })
  await field.focus()
  await page.keyboard.press('ArrowDown')
  await expect(option('Duplicate')).toHaveAttribute('aria-selected', 'true')
  await page.keyboard.press('Shift+ArrowDown')
  await expect(option('Duplicate')).toHaveAttribute('aria-selected', 'true')
  await field.fill('zzz')
  await expect(one.getByRole('option')).toHaveCount(0)
  await field.fill('set')
  await expect(one.getByRole('option')).toHaveCount(1)
  await expect(two.getByRole('option')).toHaveCount(3)
  await page.keyboard.press('Enter')
  await option('Settings').click()
  expect((await heard()).map(([, detail]) => (detail as { value: string }).value)).toEqual(['settings', 'settings'])
}, { events: ['rfr-command-select'] })

drive('command', 'says when nothing is found', async ({ page, one }) => {
  await one.getByRole('searchbox').fill('zzz')
  await expect(one.getByText('No results found.')).toBeVisible()
  await expect(page.locator('body > [role=status]', { hasText: 'No results found.' })).toHaveCount(1)
  await one.getByRole('searchbox').fill('set')
  await expect(one.getByText('No results found.')).toBeHidden()
}, { example: 'groups' })

drive('cookie-consent', 'keeps the choice for the next page', async ({ page, one }) => {
  // Both banners stand at the same edge, so the second covers the first.
  await one.getByRole('button', { name: 'Customize' }).press('Enter')
  await expect(one.getByText('Cookie preferences')).toBeFocused()
  await one.getByRole('button', { name: 'Save preferences' }).press('Enter')
  await expect(one.locator('[data-rfr-cookie-consent]')).toBeHidden()
  expect(await page.evaluate(() => JSON.parse(localStorage.getItem('rfr-cookie-consent')!).preferences)).toMatchObject({ necessary: true })
})

drive('install-prompt', 'shows once the browser offers to install, and not again', async ({ page, one, two }) => {
  const offer = () => page.evaluate(() => window.dispatchEvent(Object.assign(new Event('beforeinstallprompt'), { prompt() {} })))
  const banner = (copy: typeof one) => copy.getByRole('region', { name: 'Install application' })
  await offer()
  await page.clock.runFor(5000)
  await expect(banner(one)).toBeVisible()
  // Both banners stand at the same edge, so the second covers the first.
  await one.getByRole('button', { name: 'Later' }).press('Enter')
  await expect(banner(one)).toBeHidden()
  await two.getByRole('button', { name: 'Install' }).click()
  await expect(banner(two)).toBeHidden()
}, { before: (page) => page.clock.install() })

drive('install-prompt', 'shows on a later page what the browser offered before', async ({ page, one }) => {
  await page.evaluate(() => {
    window.dispatchEvent(Object.assign(new Event('beforeinstallprompt'), { prompt: () => window.__heard.push(['asked', null]) }))
  })
  await comeBack(page)
  await page.clock.runFor(5000)
  await one.getByRole('button', { name: 'Install' }).press('Enter')
  await expect(one.getByRole('banner')).toBeHidden()
  expect(await page.evaluate(() => window.__heard)).toEqual([['asked', null]])
}, { before: (page) => page.clock.install() })
