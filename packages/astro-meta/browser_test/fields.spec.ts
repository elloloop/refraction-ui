import { drive, expect } from './drive'

/** The `value` that each event told. */
const values = (events: [string, unknown][]) => events.map(([, detail]) => (detail as { value: unknown }).value)

drive('button', 'keeps the focus while it loads, and a press does nothing', async ({ page, one }) => {
  const saving = one.getByRole('button', { name: 'Saving' })
  await saving.evaluate((button) => button.addEventListener('click', () => button.setAttribute('data-pressed', '')))
  await saving.click({ force: true })
  await expect(saving).toBeFocused()
  await page.keyboard.press('Enter')
  await expect(saving).toBeFocused()
  await expect(saving).not.toHaveAttribute('data-pressed')
})

drive('checkbox', 'is checked by mouse and keyboard', async ({ page, one, two }) => {
  const box = (copy: typeof one, name: string) => copy.getByRole('checkbox', { name })
  await expect(box(one, 'Email me about')).toHaveAttribute('aria-checked', 'mixed')
  await box(one, 'Weekly summary').click()
  await expect(box(one, 'Weekly summary')).toBeChecked()
  await expect(box(two, 'Weekly summary')).not.toBeChecked()
  await one.getByText('Weekly summary').click()
  await expect(box(one, 'Weekly summary')).not.toBeChecked()
  await box(one, 'Mentions').focus()
  await page.keyboard.press('Space')
  await expect(box(one, 'Mentions')).not.toBeChecked()
  await box(one, 'Email me about').click()
  await expect(box(one, 'Email me about')).toBeChecked()
})

drive('checklist', 'ticks its items by mouse and keyboard', async ({ page, one, two, heard }) => {
  const item = (copy: typeof one, name: string) => copy.getByRole('checkbox', { name })
  await item(one, 'Share the notes').click()
  await expect(item(one, 'Share the notes')).toBeChecked()
  await expect(one.getByText('3/3 completed')).toBeVisible()
  await expect(item(two, 'Share the notes')).not.toBeChecked()
  await item(one, 'Prepare the agenda').focus()
  await page.keyboard.press('Space')
  await expect(item(one, 'Prepare the agenda')).not.toBeChecked()
  await expect(one.getByText('2/3 completed')).toBeVisible()
  expect(await heard()).toEqual([
    ['rfr-checklist-change', { id: 'notes', checked: true, completed: 3, total: 3 }],
    ['rfr-checklist-change', { id: 'agenda', checked: false, completed: 2, total: 3 }],
  ])
}, { events: ['rfr-checklist-change'] })

drive('switch', 'is switched by mouse and keyboard', async ({ page, one, two }) => {
  const share = one.getByRole('switch', { name: 'Share usage data' })
  await share.click()
  await expect(share).toBeChecked()
  await expect(two.getByRole('switch', { name: 'Share usage data' })).not.toBeChecked()
  await page.keyboard.press('Space')
  await expect(share).not.toBeChecked()
  await one.getByText('Share usage data').click()
  await expect(share).toBeChecked()
})

drive('radio', 'moves its choice with the arrow keys', async ({ page, one, two }) => {
  const radio = (copy: typeof one, name: string) => copy.getByRole('radio', { name })
  await radio(two, 'Express').click()
  await radio(one, 'Standard').click()
  await page.keyboard.press('ArrowDown')
  await expect(radio(one, 'Express')).toBeChecked()
  await expect(radio(one, 'Express')).toBeFocused()
  await page.keyboard.press('ArrowUp')
  await expect(radio(one, 'Standard')).toBeChecked()
  // From the first to the last.
  await page.keyboard.press('ArrowUp')
  await expect(radio(one, 'Express')).toBeChecked()
  await page.keyboard.press('Home')
  await expect(radio(one, 'Standard')).toBeChecked()
  await page.keyboard.press('End')
  await expect(radio(one, 'Express')).toBeFocused()
  await expect(radio(two, 'Express')).toBeChecked()
  await expect(one.getByRole('radio', { checked: true })).toHaveCount(1)
})

drive('segmented-control', 'moves its choice with the arrow keys', async ({ page, one, two }) => {
  const range = one.getByRole('radiogroup', { name: 'Range' })
  await range.getByRole('radio', { name: 'Week' }).focus()
  await page.keyboard.press('ArrowRight')
  await expect(range.getByRole('radio', { name: 'Month' })).toBeChecked()
  await page.keyboard.press('ArrowRight')
  await expect(range.getByRole('radio', { name: 'Day' })).toBeFocused()
  await range.getByRole('radio', { name: 'Week' }).click()
  await expect(range.getByRole('radio', { checked: true })).toHaveText('Week')
  await one.getByRole('radio', { name: 'List' }).click()
  await expect(range.getByRole('radio', { checked: true })).toHaveText('Week')
  await expect(two.getByRole('radio', { name: 'Grid' })).toBeChecked()
})

drive('segmented-control', 'without a choice starts at the first item that can be chosen', async ({ page, one }) => {
  await one.getByRole('radio', { name: 'Tomorrow' }).focus()
  await expect(one.getByRole('radio', { checked: true })).toHaveCount(0)
  await page.keyboard.press('Space')
  await expect(one.getByRole('radio', { name: 'Tomorrow' })).toBeChecked()
}, { example: 'noneChosen' })

drive('rating-scale', 'is chosen by mouse and keyboard, and stops at its ends', async ({ page, one, two, heard }) => {
  const point = (copy: typeof one, name: string) => copy.getByRole('radio', { name })
  await point(one, '2').click()
  await expect(point(one, '2')).toBeChecked()
  await page.keyboard.press('ArrowRight')
  await expect(point(one, '3')).toBeFocused()
  await page.keyboard.press('End')
  await page.keyboard.press('ArrowRight')
  await expect(point(one, '5')).toBeChecked()
  await expect(one.getByRole('radio', { checked: true })).toHaveCount(1)
  await expect(point(two, '4')).toBeChecked()
  expect(values(await heard())).toEqual([2, 3, 5])
}, { events: ['rfr-value-change'] })

drive('slider', 'follows the keys and the pointer', async ({ page, one, two, heard }) => {
  const volume = one.getByRole('slider', { name: 'Volume' })
  await volume.focus()
  await page.keyboard.press('ArrowRight')
  await expect(volume).toHaveValue('71')
  await page.keyboard.press('Home')
  await expect(volume).toHaveValue('0')
  const box = (await volume.boundingBox())!
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2)
  await expect(volume).toHaveValue('50')
  await expect(two.getByRole('slider', { name: 'Volume' })).toHaveValue('70')
  expect(values(await heard())).toEqual([71, 0, 50])
}, { events: ['rfr-value-change'] })

drive('otp-input', 'moves along while it is typed in', async ({ page, one, two, heard }) => {
  const boxes = one.getByRole('textbox')
  await boxes.nth(3).click()
  await page.keyboard.type('1x73')
  await expect(boxes.nth(5)).toBeFocused()
  expect(await boxes.evaluateAll((all) => all.map((box) => (box as HTMLInputElement).value).join(''))).toBe('604173')
  expect((await heard()).at(-1)).toEqual(['rfr-otp-complete', { value: '604173' }])
  await page.keyboard.press('Backspace')
  await page.keyboard.press('Backspace')
  await expect(boxes.nth(4)).toBeFocused()
  await expect(boxes.nth(4)).toHaveValue('')
  await expect(two.getByRole('textbox').nth(3)).toHaveValue('')
}, { events: ['rfr-otp-change', 'rfr-otp-complete'] })

drive('password-input', 'shows and hides what is typed', async ({ page, one, two }) => {
  const field = one.locator('input')
  await expect(field).toHaveAttribute('type', 'password')
  const toggle = one.getByRole('button')
  await toggle.focus()
  await page.keyboard.press('Enter')
  await expect(field).toHaveAttribute('type', 'text')
  await expect(field).toHaveValue('correct horse')
  await expect(two.locator('input')).toHaveAttribute('type', 'password')
  await toggle.click()
  await expect(field).toHaveAttribute('type', 'password')
})

drive('search-bar', 'tells what is searched once the typing rests, and clears', async ({ page, one, two, heard }) => {
  const field = one.locator('input')
  await field.click()
  await page.keyboard.press('ArrowDown')
  await page.keyboard.press('ArrowDown')
  await expect(one.getByRole('option', { name: 'Payouts' })).toHaveAttribute('aria-selected', 'true')
  await expect(field).toBeFocused()
  await page.keyboard.press('End')
  await page.keyboard.type('out')
  await expect(one.getByRole('option', { selected: true })).toHaveCount(0)
  await expect.poll(heard).toContainEqual(['rfr-search', { value: 'payout' }])
  await one.getByRole('button').click()
  await expect(field).toHaveValue('')
  await expect(field).toBeFocused()
  await expect(one.getByRole('button')).toBeHidden()
  await expect(two.locator('input')).toHaveValue('pay')
}, { events: ['rfr-search'] })

drive('search-bar', 'shows no spinner while it only filters', async ({ one }) => {
  // All in one turn of the page, before the typing rests.
  const shown = await one.locator('input').evaluate((field: HTMLInputElement) => {
    field.value = 'a'
    field.dispatchEvent(new Event('input', { bubbles: true }))
    const isShown = (part: string) => !field.parentElement!.querySelector<HTMLElement>(part)!.hidden
    return { spinner: isShown('[role="status"]'), clear: isShown('button') }
  })
  expect(shown).toEqual({ spinner: false, clear: true })
}, { example: 'filter' })

drive('search-bar', 'keeps its text on Escape while it can only be read', async ({ one }) => {
  const left = await one.locator('input').evaluate((field: HTMLInputElement) => {
    field.value = 'pay'
    field.readOnly = true
    field.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }))
    return field.value
  })
  expect(left).toBe('pay')
}, { example: 'filter' })

drive('search-bar', 'offers what was searched for before while it is empty', async ({ page, one, two, heard }) => {
  const field = one.locator('input')
  await expect(one.getByRole('listbox')).toBeHidden()
  await field.click()
  await expect(one.getByRole('listbox', { name: 'Recent searches' })).toBeVisible()
  await expect(field).toHaveAttribute('aria-expanded', 'true')
  await expect(two.getByRole('listbox')).toBeHidden()
  await page.keyboard.press('Escape')
  await expect(one.getByRole('listbox')).toBeHidden()
  await page.keyboard.press('ArrowDown')
  await page.keyboard.press('ArrowDown')
  await page.keyboard.press('Enter')
  await expect(field).toHaveValue('refund')
  await expect(one.getByRole('listbox')).toBeHidden()
  await expect(field).toBeFocused()
  expect(await heard()).toContainEqual(['rfr-search', { value: 'refund' }])
}, { example: 'recent', events: ['rfr-search'] })

drive('slot-picker', 'chooses a day and one of its times', async ({ page, one, two, heard }) => {
  await one.getByRole('radio', { name: '3:00 PM' }).click()
  await page.keyboard.press('ArrowRight')
  await expect(one.getByRole('radio', { name: '4:30 PM' })).toBeChecked()
  await expect(two.getByRole('radio', { name: '11:00 AM' })).toBeChecked()
  expect((await heard()).map(([, detail]) => detail)).toEqual([
    { dayId: 'tue', slot: '3:00 PM' },
    { dayId: 'tue', slot: '4:30 PM' },
  ])
  await one.getByRole('radio', { name: 'Wed' }).click()
  await expect(one.getByRole('radio', { name: '4:30 PM' })).toBeHidden()
  await expect(two.getByRole('radio', { name: '4:30 PM' })).toBeVisible()
  expect((await heard()).at(-1)).toEqual(['rfr-slot-day-change', { dayId: 'wed' }])
}, { events: ['rfr-slot-change', 'rfr-slot-day-change'] })

drive('tabs', 'moves between its tabs with the arrow keys', async ({ page, one, two }) => {
  const tab = (name: string) => one.getByRole('tab', { name })
  await tab('Overview').focus()
  await page.keyboard.press('ArrowRight')
  await expect(tab('Activity')).toBeFocused()
  await expect(tab('Activity')).toHaveAttribute('aria-selected', 'true')
  await expect(one.getByRole('tabpanel')).toHaveCount(1)
  // Over the one that cannot be chosen.
  await page.keyboard.press('ArrowRight')
  await expect(tab('Overview')).toBeFocused()
  await tab('Activity').click()
  await expect(one.getByRole('tabpanel')).toHaveAccessibleName('Activity')
  await expect(two.getByRole('tabpanel')).toHaveAccessibleName('Overview')
}, { example: 'basic' })

drive('pagination', 'goes to a page and keeps to its ends', async ({ one, two, heard }) => {
  await one.getByRole('button', { name: 'next' }).click()
  await expect(one.locator('[aria-current=page]')).toHaveText('3')
  await expect(one.getByRole('button', { name: 'next' })).toBeDisabled()
  await one.getByRole('button', { name: '1' }).press('Enter')
  await expect(one.locator('[aria-current=page]')).toHaveText('1')
  await expect(two.locator('[aria-current=page]')).toHaveText('2')
  expect((await heard()).map(([, detail]) => detail)).toEqual([{ page: 3 }, { page: 1 }])
}, { events: ['rfr-page-change'] })

drive('pagination', 'keeps its numbers, arrows and names while it goes on', async ({ one }) => {
  await one.getByRole('button', { name: 'Weiter' }).click()
  await expect(one.locator('[aria-current=page]')).toHaveAccessibleName('Page 11')
  await expect(one.getByRole('button')).toHaveText(['←Zurück', '1', '10', '11', '12', '20', 'Weiter→'])
  await expect(one.getByText('·')).toHaveCount(2)
}, { example: 'own' })

drive('wizard', 'goes on, back and to its end', async ({ one, two, heard }) => {
  const current = (copy: typeof one) => copy.locator('[aria-current=step]')
  await expect(current(one)).toHaveText('2')
  await one.getByRole('button', { name: 'Next' }).click()
  await expect(current(one)).toHaveText('3')
  await one.getByRole('button', { name: 'Complete' }).click()
  await one.getByRole('button', { name: 'Back' }).press('Enter')
  await expect(current(one)).toHaveText('2')
  await expect(current(two)).toHaveText('2')
  expect((await heard()).map(([name]) => name)).toEqual(['rfr-wizard-step', 'rfr-wizard-complete', 'rfr-wizard-step'])
}, { events: ['rfr-wizard-step', 'rfr-wizard-complete'] })

drive('wizard', 'opens a finished step and keeps the focus on it', async ({ page, one, two, heard }) => {
  const step = (copy: typeof one, name: string) => copy.getByRole('button', { name })
  await step(one, 'Account').click()
  await expect(one.locator('[aria-current=step]')).toHaveText('Account')
  await expect(step(one, 'Account')).toBeFocused()
  await expect(step(one, 'Team')).toHaveCount(0)
  await expect(step(one, 'Review')).toHaveCount(0)
  await page.keyboard.press('Enter')
  await one.getByRole('button', { name: 'Next' }).click()
  await expect(one.locator('[aria-current=step]')).toHaveText('Team')
  await step(one, 'Account').press('Enter')
  await expect(two.locator('[aria-current=step]')).toHaveText('Review')
  expect((await heard()).map(([, detail]) => detail)).toEqual([{ index: 0 }, { index: 1 }, { index: 0 }])
}, { example: 'opens', events: ['rfr-wizard-step'] })

drive('wizard', 'stays on its step while it works', async ({ one, heard }) => {
  await one.getByRole('button', { name: 'Sending…' }).click({ force: true })
  await expect(one.getByRole('button', { name: 'Back' })).toBeDisabled()
  await expect(one.getByRole('button', { name: 'Account' })).toBeDisabled()
  expect(await heard()).toEqual([])
}, { example: 'busy', events: ['rfr-wizard-step', 'rfr-wizard-complete'] })

drive('theme', 'keeps the chosen theme and shows it on both toggles', async ({ page, one, two }) => {
  const dark = (copy: typeof one) => copy.getByRole('radio', { name: 'Dark' })
  await dark(one).click()
  await expect(page.locator('html')).toHaveClass(/dark/)
  await expect(dark(one)).toBeChecked()
  await expect(dark(two)).toBeChecked()
  await dark(one).press('ArrowRight')
  await expect(one.getByRole('radio', { checked: true })).not.toHaveAccessibleName('Dark')
})

drive('theme', 'shows the default until something is chosen', async ({ page, one }) => {
  const chosen = one.getByRole('radio', { checked: true })
  await expect(chosen).toHaveAccessibleName('Dark')
  await one.getByRole('radio', { name: 'System' }).click()
  await page.reload()
  await expect(chosen).toHaveAccessibleName('System')
}, { example: 'darkByDefault' })

drive('theme', 'opens as a menu and moves with the arrow keys', async ({ page, one }) => {
  await one.getByRole('button').click()
  await expect(one.getByRole('menu')).toBeVisible()
  await one.getByRole('menuitemradio', { name: 'Dark' }).click()
  await expect(page.locator('html')).toHaveClass(/dark/)
  await expect(one.getByRole('menu')).toBeHidden()
  await one.getByRole('button').click()
  await page.keyboard.press('Escape')
  await expect(one.getByRole('menu')).toBeHidden()
  await expect(one.getByRole('button')).toBeFocused()
}, { example: 'dropdown' })

drive('inline-editor', 'is edited, saved and left', async ({ page, one, two, heard }) => {
  await one.getByRole('button', { name: 'Click to edit' }).click()
  const field = one.getByRole('textbox')
  await expect(field).toBeFocused()
  await field.fill('Lunch on Monday.')
  await one.getByRole('button', { name: 'Save' }).click()
  await expect(field).toBeHidden()
  await expect(one).toContainText('Lunch on Monday.')
  await expect(two).toContainText('Team lunch on Friday.')
  await two.getByRole('button', { name: 'Click to edit' }).focus()
  await page.keyboard.press('Enter')
  await two.getByRole('textbox').fill('No')
  await two.getByRole('button', { name: 'Cancel' }).click()
  await expect(two.getByRole('textbox')).toBeHidden()
  await expect(two).toContainText('Team lunch on Friday.')
  expect((await heard()).map(([name, detail]) => [name, (detail as { value?: string } | null)?.value])).toEqual([
    ['rfr-inline-editor-save', 'Lunch on Monday.'],
    ['rfr-inline-editor-cancel', undefined],
  ])
}, { events: ['rfr-inline-editor-save', 'rfr-inline-editor-cancel'] })

drive('code-editor', 'tells what is typed', async ({ page, one, two, heard }) => {
  const field = one.getByRole('textbox')
  const before = await two.getByRole('textbox').inputValue()
  await field.click()
  await page.keyboard.press('ControlOrMeta+Home')
  await page.keyboard.type('// ')
  expect((await heard()).length).toBe(3)
  await expect(two.getByRole('textbox')).toHaveValue(before)
}, { events: ['rfr-code-editor-change'] })

drive('calendar', 'moves by month and by day and takes one day', async ({ page, one, two, heard }) => {
  const day = (name: RegExp) => one.getByRole('gridcell', { name })
  await one.getByRole('button', { name: 'Next month' }).press('Enter')
  await expect(one.getByRole('grid')).toHaveAccessibleName('July 2026')
  await expect(two.getByRole('grid')).toHaveAccessibleName('June 2026')
  await one.getByRole('button', { name: 'Previous month' }).click()
  await day(/June 18, 2026/).focus()
  await page.keyboard.press('ArrowRight')
  await expect(day(/June 19, 2026/)).toBeFocused()
  await page.keyboard.press('ArrowUp')
  await page.keyboard.press('Enter')
  await expect(day(/June 12, 2026/)).toHaveAttribute('aria-selected', 'true')
  await expect(day(/June 18, 2026/)).not.toHaveAttribute('aria-selected', 'true')
  expect((await heard()).length).toBe(1)
  await page.keyboard.press('PageDown')
  await expect(day(/July 12, 2026/)).toBeFocused()
}, { events: ['rfr-calendar-select'] })

drive('payment', 'chooses a way to pay with the first and the last key', async ({ page, two }) => {
  // The copies share one name, under which a page has one choice: that of the last.
  const way = (name: string) => two.getByRole('radio', { name })
  await expect(way('Bank transfer')).toBeChecked()
  await way('Bank transfer').focus()
  await page.keyboard.press('Home')
  await expect(way('Card')).toBeChecked()
  await expect(way('Card')).toBeFocused()
  await page.keyboard.press('End')
  await expect(way('Bank transfer')).toBeChecked()
  await two.getByText('Ending in 4242').click()
  await expect(way('Card')).toBeChecked()
}, { example: 'methods' })
