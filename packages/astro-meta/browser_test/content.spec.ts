import { drive, expect, test } from './drive'

const CHAT_EVENTS = [
  'send',
  'react',
  'open-thread',
  'reply',
  'edit-message',
  'delete-message',
  'new-conversation',
  'select-conversation',
  'delete-conversation',
  'threading-mode',
].map((name) => `rfr:${name}`)

for (const [slug, first, second] of [
  ['accordion', 'Can I cancel?', 'Can I add my team?'],
  ['carousel', 'Can I send it back?', 'How do I reach you?'],
])
  drive(slug, 'opens one part and closes the other', async ({ page, one, two }) => {
    const trigger = (copy: typeof one, name: string) => copy.getByRole('button', { name })
    await expect(trigger(one, first)).toHaveAttribute('aria-expanded', 'true')
    await trigger(one, second).focus()
    await page.keyboard.press('Enter')
    await expect(trigger(one, second)).toHaveAttribute('aria-expanded', 'true')
    await expect(trigger(one, first)).toHaveAttribute('aria-expanded', 'false')
    await expect(trigger(two, first)).toHaveAttribute('aria-expanded', 'true')
    const panel = async (name: string) => one.locator(`#${await trigger(one, name).getAttribute('aria-controls')}`)
    await expect(await panel(second)).toBeVisible()
    await expect(await panel(first)).toBeHidden()
    await trigger(one, first).click()
    await expect(await panel(first)).toBeVisible()
  })

drive('carousel', 'turns its pages', async ({ page, one, two }) => {
  const button = (copy: typeof one, name: string) => copy.getByRole('button', { name, exact: true })
  const shows = async (copy: typeof one, number: number, text: string) => {
    await expect(button(copy, `Page ${number}`)).toHaveAttribute('aria-current', 'true')
    await expect(copy.locator('[aria-current=true]')).toHaveCount(1)
    await expect(copy.getByText(text)).toBeInViewport({ ratio: 0.9 })
  }
  await expect(button(one, 'Previous')).toHaveAttribute('aria-disabled', 'true')
  await button(one, 'Next').click()
  await shows(one, 2, 'Second')
  await one.getByRole('group', { name: 'Page 2' }).focus()
  await page.keyboard.press('ArrowRight')
  await shows(one, 3, 'Third')
  await expect(button(one, 'Next')).toHaveAttribute('aria-disabled', 'true')
  await button(one, 'Page 1').click()
  await shows(one, 1, 'First')
  await shows(two, 1, 'First')
}, { example: 'slides' })

drive('code-block', 'copies its code, and is ready again', async ({ one, two, heard }) => {
  const button = (copy: typeof one, name: string) => copy.getByRole('button', { name, exact: true })
  await button(one, 'Copy').click()
  await expect(button(one, 'Copied')).toBeVisible()
  await expect(button(two, 'Copy')).toBeVisible()
  expect(await heard()).toEqual([['copied', 'const tags = [\'<b>\', "a" + 1] // two\nprint(tags)']])
  await expect(button(one, 'Copy')).toBeVisible()
}, {
  example: 'withItsCode',
  events: ['copied'],
  before: (page) =>
    page.addInitScript(() => {
      const writeText = async (detail: string) => void document.dispatchEvent(new CustomEvent('copied', { detail }))
      Object.defineProperty(navigator, 'clipboard', { value: { writeText } })
    }),
})

drive('log-viewer', 'hides a level, and copies what is shown', async ({ one, two, heard }) => {
  const button = (copy: typeof one, name: string) => copy.getByRole('button', { name, exact: true })
  await button(one, 'Debug').click()
  await expect(button(one, 'Debug')).toHaveAttribute('aria-pressed', 'false')
  await expect(one.getByText('Reading the timetable')).toBeHidden()
  await expect(two.getByText('Reading the timetable')).toBeVisible()
  await button(one, 'Error').press('Enter')
  await button(one, 'Copy logs').click()
  await expect(one.getByRole('status')).toHaveText('Logs copied to clipboard')
  const [[, copied]] = (await heard()) as [[string, string]]
  expect(copied.replace(/\d\d:\d\d:\d\d/g, 'TIME')).toBe(
    '[TIME] [INFO] Ready\n  Data: {stops: 12, lines: [A, B]}\n[TIME] [WARNING] The server was slow to answer\n',
  )
  await expect(one.getByRole('status')).toBeEmpty()
  await button(one, 'Info').click()
  await button(one, 'Warn').click()
  await expect(one.getByText('No logs to display')).toBeVisible()
  await expect(button(one, 'Copy logs')).toBeDisabled()
  await button(one, 'Error').click()
  await expect(one.getByText('No answer')).toBeVisible()
}, {
  example: 'filtered',
  events: ['copied'],
  before: (page) =>
    page.addInitScript(() => {
      const writeText = async (detail: string) => void document.dispatchEvent(new CustomEvent('copied', { detail }))
      Object.defineProperty(navigator, 'clipboard', { value: { writeText } })
    }),
})

drive('collapsible', 'opens and closes', async ({ page, one, two }) => {
  const trigger = one.getByRole('button', { name: 'Instructions' })
  await expect(one.getByText('Leave it with a neighbour.')).toBeHidden()
  await trigger.focus()
  await page.keyboard.press('Space')
  await expect(one.getByText('Leave it with a neighbour.')).toBeVisible()
  await expect(trigger).toHaveAttribute('aria-expanded', 'true')
  await expect(two.getByText('Leave it with a neighbour.')).toBeHidden()
  await trigger.click()
  await expect(one.getByText('Leave it with a neighbour.')).toBeHidden()
})

drive('data-table', 'sorts by a heading', async ({ one, two }) => {
  const names = (copy: typeof one) => copy.locator('tbody tr td:first-child')
  await expect(names(one)).toHaveText(['Grace Hopper', 'Ada Lovelace', 'Alan Turing'])
  await one.getByRole('button', { name: 'Name' }).press('Enter')
  await expect(names(one)).toHaveText(['Ada Lovelace', 'Alan Turing', 'Grace Hopper'])
  await expect(one.getByRole('columnheader', { name: 'Name' })).toHaveAttribute('aria-sort', 'ascending')
  await one.getByRole('button', { name: 'Name' }).click()
  await expect(names(one)).toHaveText(['Grace Hopper', 'Alan Turing', 'Ada Lovelace'])
  await expect(names(two)).toHaveText(['Grace Hopper', 'Ada Lovelace', 'Alan Turing'])
}, { example: 'plain' })

drive('data-table', 'filters its rows and brings them back', async ({ one, two }) => {
  const names = (copy: typeof one) => copy.locator('tbody tr td:first-child')
  const filter = one.getByRole('textbox', { name: 'Filter Name' })
  await filter.fill('al')
  await expect(names(one)).toHaveText(['Alan Turing'])
  await filter.fill('nobody')
  await expect(names(one)).toHaveText(['No data available'])
  await filter.fill('')
  await expect(names(one)).toHaveText(['Grace Hopper', 'Ada Lovelace', 'Alan Turing'])
  await expect(names(two)).toHaveCount(3)
}, { example: 'plain' })

drive('data-table', 'sorts amounts, dates and steps by what they are', async ({ one }) => {
  const rows = one.locator('tbody tr td:first-child')
  const press = (name: string) => one.getByRole('button', { name }).click()
  await expect(rows).toHaveText(['A-7', 'A-10', 'A-8', 'A-9'])
  await press('Total')
  await expect(rows).toHaveText(['A-8', 'A-10', 'A-7', 'A-9'])
  await press('Placed')
  await expect(rows).toHaveText(['A-8', 'A-9', 'A-7', 'A-10'])
  await press('Step')
  await expect(rows).toHaveText(['A-9', 'A-7', 'A-8', 'A-10'])
  await press('Step')
  await expect(rows).toHaveText(['A-10', 'A-8', 'A-9', 'A-7'])
}, { example: 'values' })

drive('data-table', 'goes on loading while its header is used', async ({ one }) => {
  await one.getByRole('textbox', { name: 'Filter Order' }).fill('nobody')
  await one.getByRole('button', { name: 'Total' }).click()
  await expect(one.locator('tbody tr[aria-hidden=true]')).toHaveCount(3)
  await expect(one.getByText('No data available')).toHaveCount(0)
}, { example: 'loading' })

drive('data-table', 'keeps what is drawn in its cells when it sorts', async ({ one, two }) => {
  const rows = (copy: typeof one) => copy.locator('tbody tr')
  await expect(rows(one)).toHaveText([/Katherine.*\$4,820/, /Grace/, /Ada/, /Edsger/, /Margaret/, /Alan/])
  await one.getByRole('button', { name: 'Customer' }).click()
  await expect(rows(one)).toHaveText([/Ada/, /Alan/, /Edsger/, /Grace/, /Katherine.*\$4,820/, /Margaret/])
  await expect(rows(one).locator('td:first-child img')).toHaveCount(6)
  await expect(rows(one).first()).toHaveAttribute('aria-selected', 'true')
  await expect(rows(two).first()).toContainText('Katherine')
})

drive('data-table', 'selects rows, and all of a page', async ({ one, two, heard }) => {
  const box = (name: string) => one.getByRole('checkbox', { name })
  const all = box('Select all rows on this page')
  // The second page: A-8 and A-7, both selected.
  await expect(one.locator('tbody tr:visible td:nth-child(2)')).toHaveText(['A-8', 'A-7'])
  await expect(all).toHaveAttribute('aria-checked', 'true')
  await box('Select A-8').click()
  await expect(all).toHaveAttribute('aria-checked', 'mixed')
  await expect(one.getByRole('row', { name: 'A-8' })).toHaveAttribute('aria-selected', 'false')
  await all.press('Space')
  await expect(box('Select A-8')).toHaveAttribute('aria-checked', 'true')
  await all.click()
  await expect(box('Select A-7')).toHaveAttribute('aria-checked', 'false')
  await expect(all).toHaveAttribute('aria-checked', 'false')
  await expect(two.locator('tbody tr[aria-selected=true]:visible')).toHaveCount(2)
  expect((await heard()).map(([, detail]) => detail)).toEqual([
    { selectedIds: [0, 3] },
    { selectedIds: [0, 3, 2] },
    { selectedIds: [0] },
  ])
}, { example: 'pages', events: ['rfr-data-table-select'] })

drive('data-table', 'goes through its pages, and to the first when it is sorted or filtered', async ({ one, two }) => {
  const names = (copy: typeof one) => copy.locator('tbody tr:visible td:nth-child(2)')
  const page = one.locator('[aria-current=page]')
  await one.getByRole('button', { name: 'previous' }).click()
  await expect(names(one)).toHaveText(['A-10', 'A-9'])
  await expect(one.getByRole('checkbox', { name: 'Select all rows on this page' })).toHaveAttribute('aria-checked', 'mixed')
  await one.getByRole('button', { name: 'next' }).click()
  await one.getByRole('button', { name: 'Total' }).click()
  await expect(names(one)).toHaveText(['A-8', 'A-10'])
  await expect(page).toHaveText('1')
  await one.getByRole('textbox', { name: 'Filter Order' }).fill('A-7')
  await expect(names(one)).toHaveText(['A-7'])
  await expect(page).toBeHidden()
  await one.getByRole('textbox', { name: 'Filter Order' }).fill('')
  await expect(names(one)).toHaveText(['A-8', 'A-10'])
  await one.getByRole('button', { name: 'next' }).click()
  await expect(names(one)).toHaveText(['A-7', 'A-9'])
  await expect(names(two)).toHaveText(['A-8', 'A-7'])
}, { example: 'pages' })

drive('file-tree', 'opens folders and moves with the arrow keys', async ({ page, one, two, heard }) => {
  const item = (copy: typeof one, name: string) => copy.getByRole('treeitem', { name })
  await item(one, 'checkout').click()
  await expect(item(one, 'page.tsx')).toBeHidden()
  await expect(item(one, 'checkout')).toHaveAttribute('aria-expanded', 'false')
  await expect(item(two, 'page.tsx')).toBeVisible()
  await page.keyboard.press('ArrowRight')
  await page.keyboard.press('ArrowRight')
  await expect(item(one, 'page.tsx')).toBeFocused()
  await page.keyboard.press('ArrowDown')
  await page.keyboard.press('Enter')
  await expect(item(one, 'total.ts')).toHaveAttribute('aria-selected', 'true')
  await page.keyboard.press('ArrowLeft')
  await expect(item(one, 'checkout')).toBeFocused()
  await page.keyboard.press('Enter')
  await expect(item(one, 'checkout')).toHaveAttribute('aria-expanded', 'false')
  await expect(item(one, 'checkout')).toHaveAttribute('aria-selected', 'true')
  await page.keyboard.press('End')
  await expect(item(one, 'README.md')).toBeFocused()
  expect(await heard()).toEqual([
    ['rfr-file-tree-select', { id: 'checkout' }],
    ['rfr-file-tree-toggle', { id: 'checkout', expanded: false }],
    ['rfr-file-tree-toggle', { id: 'checkout', expanded: true }],
    ['rfr-file-tree-select', { id: 'total' }],
    ['rfr-file-tree-select', { id: 'checkout' }],
    ['rfr-file-tree-toggle', { id: 'checkout', expanded: false }],
  ])
}, { events: ['rfr-file-tree-select', 'rfr-file-tree-toggle'] })

drive('sortable-list', 'moves a row with the arrow keys and by dragging', async ({ page, one, two, heard }) => {
  const rows = (copy: typeof one) => copy.getByRole('listitem')
  await one.getByRole('button', { name: 'Reorder item First call' }).focus()
  await page.keyboard.press('ArrowDown')
  await expect(rows(one)).toHaveText([/Technical/, /First/, /Final/])
  await expect(rows(one).nth(1).getByRole('button')).toBeFocused()
  await expect(page.getByText('Moved to 2 of 3')).toBeAttached()
  await rows(one).nth(2).getByRole('button').dragTo(rows(one).first())
  await expect(rows(one)).toHaveText([/Final/, /Technical/, /First/])
  await expect(page.getByText('Moved to 1 of 3')).toBeAttached()
  await expect(rows(two)).toHaveText([/First/, /Technical/, /Final/])
  expect((await heard()).at(-1)![1]).toEqual({ ids: ['Final interview', 'Technical interview', 'First call'] })
}, { events: ['rfr-reorder'] })

drive('sortable-list', 'moves a row with a finger, and says so in words of yours', async ({ page, one, heard }) => {
  const rows = one.getByRole('listitem')
  const finger = { pointerId: 7, pointerType: 'touch', bubbles: true, cancelable: true }
  await rows.first().getByRole('button').dispatchEvent('pointerdown', finger)
  const last = (await rows.last().boundingBox())!
  await page.locator('body').dispatchEvent('pointermove', { ...finger, clientY: last.y + last.height - 2 })
  await expect(rows).toHaveText([/Technical/, /Final/, /First/])
  await page.locator('body').dispatchEvent('pointerup', finger)
  await expect(page.getByText('Platz 3 von 3')).toBeAttached()
  expect((await heard()).at(-1)![1]).toEqual({ ids: ['Technical interview', 'Final interview', 'First call'] })
}, { example: 'inOtherWords', events: ['rfr-reorder'] })

// The pictures of these examples are not on the server.
drive('audio-room', 'leaves the initials when a picture fails', async ({ one, two }) => {
  for (const copy of [one, two]) {
    const orb = copy.getByRole('img', { name: 'Imani' })
    await expect(orb).toHaveText('I')
    await expect(orb.locator('img')).toHaveCount(0)
  }
}, { example: 'states' })

for (const [slug, example] of [
  ['video-tile', 'states'],
  ['video-grid', 'default'],
])
  drive(slug, 'shows the initials when a picture fails', async ({ one, two }) => {
    for (const copy of [one, two]) {
      const tile = copy.getByRole('group', { name: 'Imani' })
      await expect(tile.locator('svg text')).toHaveText('I')
      await expect(tile.locator('img')).toHaveCount(0)
    }
  }, { example })

drive('kanban-board', 'shows the cards left out', async ({ page, one, two }) => {
  await expect(one.getByText('Send the draft')).toBeHidden()
  await one.getByRole('button', { name: '1 more' }).focus()
  await page.keyboard.press('Enter')
  await expect(one.getByText('Send the draft')).toBeVisible()
  await expect(one.locator(':focus')).toContainText('Send the draft')
  await expect(two.getByText('Send the draft')).toBeHidden()
})

drive('kanban-board', 'moves a card with a key, a menu and the pointer', async ({ page, one, two, heard }) => {
  const column = (name: string) => one.locator(`[data-rfr-kanban-name="${name}"][data-rfr-kanban-column]`)
  const titles = (name: string) => column(name).locator('[data-rfr-kanban-item] p:first-child')
  await expect(column('To do')).toContainText('3 of 2, over the limit')

  const move = one.getByRole('button', { name: 'Move Call the printer' })
  await move.focus()
  await page.keyboard.press('Shift+ArrowRight')
  await expect(titles('Done')).toHaveText(['Call the printer'])
  await expect(titles('To do')).toHaveText(['Order paper', 'Send the draft'])
  await expect(move).toBeFocused()
  await expect(column('To do')).toContainText('2/2')
  await expect(column('To do')).not.toContainText('over the limit')
  await expect(page.getByRole('status').filter({ hasText: 'Moved Call the printer to Done, 1 of 1' })).toBeAttached()

  await one.getByRole('button', { name: 'Move Send the draft' }).click()
  await one.getByRole('menuitem', { name: 'Move up' }).click()
  await expect(titles('To do')).toHaveText(['Send the draft', 'Order paper'])

  const from = (await titles('To do').first().boundingBox())!
  const to = (await column('Done').boundingBox())!
  await page.mouse.move(from.x + 5, from.y + 5)
  await page.mouse.down()
  await page.mouse.move(to.x + 20, to.y + to.height - 5, { steps: 5 })
  await expect(column('Done')).toHaveAttribute('data-rfr-kanban-over', '')
  await page.mouse.up()
  await expect(titles('Done')).toHaveText(['Call the printer', 'Send the draft'])

  // The end of a drag is no press on the card.
  expect((await heard()).map(([name, detail]) => [name, (detail as { to: string; index: number }).to])).toEqual([
    ['rfr-kanban-move', 'done'],
    ['rfr-kanban-move', 'todo'],
    ['rfr-kanban-move', 'done'],
  ])
  await titles('Done').first().click()
  await one.getByRole('button', { name: 'Add task to Done' }).click()
  expect(await heard()).toEqual([
    ['rfr-kanban-card-click', { cardId: '1', columnId: 'done' }],
    ['rfr-kanban-add', { columnId: 'done' }],
  ])
  await expect(two.locator('[data-rfr-kanban-item]')).toHaveCount(3)
  await expect(two.getByText('3/2')).toBeVisible()
}, { example: 'moving', events: ['rfr-kanban-move', 'rfr-kanban-card-click', 'rfr-kanban-add'] })

drive('slide-viewer', 'moves between its slides', async ({ page, one, two }) => {
  const next = one.getByRole('button', { name: 'Next slide' })
  await next.click()
  await expect(one).toContainText('Which gas does it give off?')
  await page.keyboard.press('ArrowRight')
  await expect(one).toContainText('Sugar stays, oxygen leaves.')
  await expect(one).toContainText('4 / 4')
  await one.getByRole('button', { name: /bookmark/i }).click()
  await expect(one.getByRole('button', { name: /bookmark/i })).toHaveAttribute('aria-pressed', 'true')
  await expect(two).toContainText('2 / 4')
})

drive('reaction-bar', 'counts a reaction and takes it back', async ({ one, two, heard }) => {
  const thumb = one.getByRole('button', { name: /👍/ })
  await expect(thumb).toHaveAttribute('aria-pressed', 'true')
  await thumb.click()
  await expect(thumb).toHaveAttribute('aria-pressed', 'false')
  await expect(thumb).toContainText('4')
  await thumb.press('Enter')
  await expect(thumb).toContainText('5')
  await one.getByRole('button', { name: /🎉/ }).click()
  await expect(two.getByRole('button', { name: /👍/ })).toContainText('5')
  expect((await heard()).length).toBe(3)
}, { events: ['rfr-reaction-toggle'] })

drive('thread-view', 'tells what is pressed and lets the page open a file itself', async ({ page, one, heard }) => {
  await page.evaluate(() => document.addEventListener('attachment', (event) => event.preventDefault()))
  await one.getByRole('button', { name: '👍 2' }).click()
  await one.getByRole('button', { name: 'Reply to Theo' }).last().press('Enter')
  await one.getByRole('link', { name: 'notes.pdf' }).click()
  expect(await heard()).toEqual([
    ['react', { messageId: 'm1', emoji: '👍' }],
    ['reply', { messageId: 'm2' }],
    ['attachment', { messageId: 'm2', attachmentId: 'a1', href: 'https://example.com/notes.pdf' }],
  ])
  expect(page.context().pages()).toHaveLength(1)
}, { example: 'withFile', events: ['react', 'reply', 'attachment'] })

drive('avatar-group', 'shows the letters where the picture does not come', async ({ one }) => {
  const ada = one.getByRole('img', { name: 'Ada Lovelace' })
  await expect(ada.locator('img')).toBeVisible()
  await expect(ada).not.toContainText('AL')
  await expect(one.getByRole('img', { name: 'Grace Hopper' })).toHaveText('GH')
})

drive('avatar', 'shows the letters where the picture does not come', async ({ one }) => {
  await expect(one.getByText('GH')).toBeVisible()
  const picture = one.locator('img').first()
  const letters = one.getByText('AT', { exact: true })
  await expect(picture).toBeVisible()
  await expect(letters).toBeHidden()
  await picture.evaluate((img: HTMLImageElement) => (img.src = '/nobody.png'))
  await expect(letters).toBeVisible()
  await expect(picture).toBeHidden()
})

drive('graph-view', 'tells which node is pressed', async ({ page, one, heard }) => {
  await one.getByRole('button', { name: 'Trees' }).click()
  await one.getByRole('button', { name: 'Graphs' }).focus()
  await page.keyboard.press('Enter')
  expect((await heard()).map(([, detail]) => detail)).toEqual([{ id: 'trees' }, { id: 'graphs' }])
}, { example: 'pressable', events: ['rfr-graph-node-click'] })

drive('flow-editor', 'selects a node', async ({ page, one, two, heard }) => {
  const node = (copy: typeof one, name: string) => copy.getByRole('button', { name })
  await node(one, 'Order').click()
  await expect(node(one, 'Order')).toHaveAttribute('aria-pressed', 'true')
  await expect(node(one, 'Payment')).toHaveAttribute('aria-pressed', 'false')
  await expect(node(two, 'Payment')).toHaveAttribute('aria-pressed', 'true')
  await node(one, 'Payment').focus()
  await page.keyboard.press('Space')
  expect((await heard()).map(([, detail]) => detail)).toEqual([{ id: 'order' }, { id: 'pay' }])
}, { events: ['rfr-flow-node-click'] })

drive('flow-editor', 'has nodes that follow the pointer and the arrow keys, with their edges', async ({ page, one, two, heard }) => {
  const node = (copy: typeof one) => copy.getByRole('button', { name: 'Order' })
  const at = async (copy: typeof one) => {
    const box = (await node(copy).boundingBox())!
    return [Math.round(box.x), Math.round(box.y)]
  }
  // Where the edge starts, in pixels from the right side of its node.
  const gap = () => one.locator('[data-rfr-flow-edge] path').evaluate((path: SVGPathElement) => {
    const start = path.getPointAtLength(0).matrixTransform(path.getScreenCTM()!)
    const box = path.closest('[data-rfr-flow-editor]')!.querySelector('[data-rfr-flow-node]')!.getBoundingClientRect()
    return [Math.round(start.x - box.right), Math.round(start.y - (box.top + box.height / 2))]
  })
  const drag = async (dx: number, dy: number) => {
    // Near its right side, as the left one is out of sight once zoomed in.
    const box = (await node(one).boundingBox())!
    const [x, y] = [box.x + box.width - 20, box.y + 20]
    await page.mouse.move(x, y)
    await page.mouse.down()
    await page.mouse.move(x + dx, y + dy, { steps: 4 })
    await page.mouse.up()
  }
  const [[x, y], other, payment] = [await at(one), await at(two), await one.getByRole('button', { name: 'Payment' }).boundingBox()]
  await drag(40, 24)
  expect(await at(one)).toEqual([x + 40, y + 24])
  expect(await gap()).toEqual([0, 0])
  await node(one).press('ArrowRight')
  expect(await at(one)).toEqual([x + 48, y + 24])
  expect(await gap()).toEqual([0, 0])
  // The canvas stayed, a drag chooses nothing, and the other editor is left alone.
  expect(await one.getByRole('button', { name: 'Payment' }).boundingBox()).toEqual(payment)
  await expect(node(one)).toHaveAttribute('aria-pressed', 'false')
  expect(await at(two)).toEqual(other)
  const told = await heard()
  expect(new Set(told.map(([name]) => name))).toEqual(new Set(['rfr-flow-node-move']))
  expect(told.at(-1)![1]).toEqual({ id: 'order', x: 88, y: 92 })

  await one.getByRole('button', { name: 'Zoom in' }).click()
  const zoomed = await at(one)
  await drag(50, 0)
  expect(await at(one)).toEqual([zoomed[0] + 50, zoomed[1]])
  await node(one).click()
  await expect(node(one)).toHaveAttribute('aria-pressed', 'true')
}, { example: 'movable', events: ['rfr-flow-node-move', 'rfr-flow-node-click'] })

drive('infinite-canvas', 'is moved and zoomed by pointer and keyboard', async ({ page, one, two }) => {
  const note = (copy: typeof one) => copy.getByText('Research')
  const at = async (copy: typeof one) => {
    const box = (await note(copy).boundingBox())!
    return [Math.round(box.x), Math.round(box.y)]
  }
  const [[x, y], other] = [await at(one), await at(two)]
  await page.mouse.move(x + 5, y + 5)
  await page.mouse.down()
  await page.mouse.move(x + 45, y + 25, { steps: 4 })
  await page.mouse.up()
  expect(await at(one)).toEqual([x + 40, y + 20])
  await one.getByRole('group', { name: 'Sketches' }).press('ArrowRight')
  expect(await at(one)).toEqual([x, y + 20])
  const width = (await note(one).boundingBox())!.width
  await one.getByRole('button', { name: 'Zoom in' }).press('Enter')
  expect((await note(one).boundingBox())!.width).toBeCloseTo(width * 1.25, 0)
  expect(await at(two)).toEqual(other)
}, { example: 'movable' })

drive('infinite-canvas', 'is zoomed with two fingers', async ({ page, one, two }) => {
  const width = async (copy: typeof one) => (await copy.getByText('Research').boundingBox())!.width
  const [before, other] = [await width(one), await width(two)]
  const box = (await one.getByRole('group', { name: 'Sketches' }).boundingBox())!
  const screen = await page.context().newCDPSession(page)
  const fingers = (type: 'touchStart' | 'touchMove' | 'touchEnd', ...places: number[]) =>
    screen.send('Input.dispatchTouchEvent', { type, touchPoints: places.map((x, id) => ({ id, x: box.x + x, y: box.y + 120 })) })
  await fingers('touchStart', 100)
  await fingers('touchStart', 100, 140)
  await fingers('touchMove', 80, 160)
  await fingers('touchEnd')
  expect(await width(one)).toBeCloseTo(before * 2, 0)
  expect(await width(two)).toBe(other)
}, { example: 'movable' })

drive('resizable-layout', 'is resized with the pointer', async ({ page, one, two }) => {
  const width = async (copy: typeof one) => Math.round((await copy.locator('[data-rfr-resizable-layout] > *').first().boundingBox())!.width)
  const before = await width(one)
  const divider = (await one.locator('[data-rfr-divider-index="0"]').boundingBox())!
  await page.mouse.move(divider.x + divider.width / 2, divider.y + 40)
  await page.mouse.down()
  await page.mouse.move(divider.x + divider.width / 2 + 60, divider.y + 40, { steps: 4 })
  await page.mouse.up()
  expect(Math.abs((await width(one)) - before - 60)).toBeLessThan(4)
  expect(await width(two)).toBe(before)
}, { example: 'twoPanes' })

drive('resizable-layout', 'is resized with the keyboard', async ({ page, one, two }) => {
  const divider = one.getByRole('separator')
  const stands = () => divider.evaluate((line) => ['now', 'min', 'max'].map((name) => Number(line.getAttribute(`aria-value${name}`))))
  const [now, min, max] = await stands()
  expect([now, min, max]).not.toContain(NaN)
  await expect(divider).toHaveAttribute('aria-orientation', 'vertical')
  await divider.press('ArrowRight')
  expect(await stands()).toEqual([now + 5, min, max])
  await page.keyboard.press('End')
  expect((await stands())[0]).toBe(max)
  await page.keyboard.press('Home')
  expect((await stands())[0]).toBe(min)
  const pane = async (copy: typeof one) => (await copy.locator('[data-rfr-resizable-layout] > *').first().boundingBox())!.width
  expect(await pane(one)).toBeLessThan(await pane(two))
  await expect(two.getByRole('separator')).toHaveAttribute('aria-valuenow', String(now))
}, { example: 'twoPanes' })

drive('resizable-layout', 'keeps a pane in px, and closes it to a strip', async ({ page, one, two, heard }) => {
  const width = (copy: typeof one) => copy.locator('[data-rfr-pane-index="0"]').evaluate((pane) => Math.round(pane.getBoundingClientRect().width))
  const divider = one.getByRole('separator', { name: 'Width of the list' })
  expect(await width(one)).toBe(160)
  await expect(divider).toHaveAttribute('aria-valuenow', '27')

  const box = (await divider.boundingBox())!
  await page.mouse.move(box.x + box.width / 2, box.y + 40)
  await page.mouse.down()
  await page.mouse.move(box.x + box.width / 2 + 40, box.y + 40, { steps: 4 })
  await page.mouse.up()
  expect(await width(one)).toBe(200)
  expect((await heard()).at(-1)).toEqual(['rfr-sizes-change', { sizes: [200, 100] }])

  await divider.press('Enter')
  expect(await width(one)).toBe(48)
  await expect(one.locator('[data-rfr-pane-index="0"]')).toHaveAttribute('data-collapsed', 'true')
  expect((await heard()).at(-1)).toEqual(['rfr-collapsed-change', { collapsed: [true, false] }])
  const list = one.getByRole('button', { name: 'List' })
  await expect(list).toHaveAttribute('aria-expanded', 'false')
  await list.click()
  await expect(list).toHaveAttribute('aria-expanded', 'true')
  expect(await width(one)).toBe(200)
  expect(await width(two)).toBe(160)
}, { example: 'inPixels', events: ['rfr-sizes-change', 'rfr-collapsed-change'] })

drive('file-upload', 'takes a file that fits and refuses another', async ({ page, one, two, heard }) => {
  const choose = async (name: string, mimeType: string) => {
    const chooser = page.waitForEvent('filechooser')
    await one.getByRole('button', { name: 'click to upload' }).press('Enter')
    await (await chooser).setFiles({ name, mimeType, buffer: Buffer.from('bread') })
  }
  await choose('notes.txt', 'text/plain')
  await expect.poll(heard).toHaveLength(1)
  await choose('bread.png', 'image/png')
  await expect(one.getByText('bread.png')).toBeVisible()
  await expect(two.getByText('bread.png')).toHaveCount(0)
  await one.getByRole('button', { name: /remove.*bread/i }).press('Enter')
  await expect(one.getByText('bread.png')).toHaveCount(0)
}, { events: ['rfr-file-upload-error'] })

// The first listener takes the keys, as a menu or an editor would.
drive('keyboard-shortcut', 'is heard once, also where two listen', async ({ page, heard }) => {
  await page.keyboard.press('Control+k')
  await page.keyboard.press('k')
  expect((await heard()).map(([, detail]) => detail)).toEqual([{ keys: ['Ctrl', 'K'] }])
}, { example: 'listener', events: ['rfr-shortcut-trigger'] })

drive('animated-text', 'writes its text', async ({ one, two }) => {
  await expect(one.getByText('Ship it on Friday').first()).toBeVisible()
  await expect(two.getByText('Ship it on Friday').first()).toBeVisible()
}, { example: 'typewriter' })

drive('animated-text', 'tells when a text has come in', async ({ one, heard }) => {
  await expect(one.getByText('All done')).toBeVisible()
  let finished = 0
  await expect.poll(async () => (finished += (await heard()).length)).toBeGreaterThanOrEqual(2)
}, { example: 'comesIn', events: ['rfr-animated-text-finish'] })

drive('table-of-contents', 'lists the headings of the page', async ({ one, two }) => {
  for (const copy of [one, two]) await expect(copy.getByRole('link')).toHaveText(['Introduction', 'Getting started', 'Installation'])
})

drive('content-protection', 'keeps the text from being copied and hides no other', async ({ page, one }) => {
  const stopped = (name: string) =>
    one.getByText('Offer to the board').evaluate((el, type) => !el.dispatchEvent(new Event(type, { bubbles: true, cancelable: true })), name)
  expect([await stopped('copy'), await stopped('cut'), await stopped('contextmenu')]).toEqual([true, true, true])
  expect(await page.evaluate(() => document.body.dispatchEvent(new Event('copy', { bubbles: true, cancelable: true })))).toBe(true)
})

drive('content-protection', 'keeps the keyboard out of locked content and lets it reach the overlay', async ({ one }) => {
  const offer = one.getByRole('button', { name: 'Subscribe to read on' })
  await expect(one.getByRole('link', { name: 'Terms' })).toHaveCount(0)
  await one.getByText('Terms').evaluate((link) => (link as HTMLElement).focus())
  await expect(one.getByText('Terms')).not.toBeFocused()
  await offer.focus()
  await expect(offer).toBeFocused()
  await offer.click({ trial: true })
}, { example: 'locked' })

drive('waveform', 'is drawn', async ({ one, two }) => {
  const painted = (copy: typeof one) =>
    // The example has one for a wide place too, which is not shown here.
    copy.locator('canvas').filter({ visible: true }).evaluate((canvas: HTMLCanvasElement) =>
      canvas.getContext('2d')!.getImageData(0, 0, canvas.width, canvas.height).data.some((value) => value > 0),
    )
  await expect.poll(() => painted(one)).toBe(true)
  await expect.poll(() => painted(two)).toBe(true)
})

drive('line-chart', 'tells the values below the pointer', async ({ page, one }) => {
  const chart = one.locator('svg').first()
  const box = (await chart.boundingBox())!
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2)
  await expect(one.getByText('900', { exact: true }).first()).toBeVisible()
}, { example: 'area' })

drive('charts', 'tells the value below the pointer and keeps its text the size it is', async ({ page, one }) => {
  const chart = one.locator('svg').first()
  const box = (await chart.boundingBox())!
  await page.mouse.move(box.x + box.width - 40, box.y + box.height / 2)
  await expect(one.getByText('29,000', { exact: true })).toBeVisible()
  await chart.press('Home')
  await expect(one.getByText('38,000', { exact: true })).toBeVisible()

  await expect(one.getByText('Mon', { exact: true }).first()).toBeVisible()
  await chart.evaluate((svg) => (svg.parentElement!.style.width = '160px'))
  await expect(chart).toHaveAttribute('viewBox', /^0 0 160 /)
})

drive('diff-viewer', 'moves between its files and folds its list', async ({ page, one, two, heard }) => {
  const chosen = (copy: typeof one) => copy.locator('[data-rfr-diff-viewer-file][aria-current=true]')
  await one.locator('[data-rfr-diff-viewer-file="1"]').press('Enter')
  await expect(chosen(one)).toContainText('wave.ts')
  await expect(one.locator('[data-rfr-diff-viewer-tab][aria-current=true]')).toContainText('wave.ts')
  await expect(chosen(two)).toContainText('greet.ts')
  await one.locator('[data-rfr-diff-viewer-tab="0"]').click()
  await expect(chosen(one)).toContainText('greet.ts')
  await heard()
  await page.keyboard.press('b')
  await expect(chosen(one)).toBeHidden()
  // Its letters are for the whole window, so both copies hear them.
  expect((await heard()).map(([, detail]) => detail)).toEqual([{ open: false }, { open: false }])
}, { example: 'files', events: ['rfr-diff-viewer-file-select', 'rfr-diff-viewer-sidebar-toggle'] })

drive('editor-tabs', 'opens a file by pointer and keyboard, and closes it', async ({ page, one, two, heard }) => {
  const tab = (copy: typeof one, name: string) => copy.getByRole('tab', { name })
  await expect(one.getByText('print(greeting)')).toBeVisible()
  await tab(one, 'tests.py').click()
  await expect(tab(one, 'tests.py')).toHaveAttribute('aria-selected', 'true')
  await expect(tab(one, 'main.py')).toHaveAttribute('aria-selected', 'false')
  await expect(one.getByText('assert greeting')).toBeVisible()
  await expect(one.getByText('print(greeting)')).toBeHidden()
  await expect(tab(two, 'main.py')).toHaveAttribute('aria-selected', 'true')
  await tab(one, 'tests.py').press('ArrowRight')
  await expect(tab(one, 'README.md')).toBeFocused()
  await page.keyboard.press('Delete')
  await expect(one.getByRole('tab')).toHaveCount(3)
  await page.keyboard.press('ArrowRight')
  await expect(tab(one, 'main.py')).toBeFocused()
  await page.keyboard.press('Delete')
  await expect(one.getByRole('tab')).toHaveText(['tests.py', 'README.md'])
  await expect(tab(one, 'tests.py')).toBeFocused()
  await expect(two.getByRole('tab')).toHaveCount(3)
  expect(await heard()).toEqual([
    ['rfr-editor-tabs-select', { id: 'tests' }],
    ['rfr-editor-tabs-select', { id: 'readme' }],
    ['rfr-editor-tabs-select', { id: 'main' }],
    ['rfr-editor-tabs-close', { id: 'main' }],
    ['rfr-editor-tabs-select', { id: 'tests' }],
  ])
  await one.getByRole('button', { name: 'Close tests.py' }).click()
  await expect(one.getByRole('tab')).toHaveText(['README.md'])
  await expect(one.getByText('How to say hello')).toBeVisible()
}, { example: 'files', events: ['rfr-editor-tabs-select', 'rfr-editor-tabs-close'] })

drive('emoji-picker', 'finds an emoji and gives it', async ({ page, one, two, heard }) => {
  const emojis = (copy: typeof one) => copy.getByRole('grid').getByRole('button')
  const field = one.getByRole('searchbox')
  await field.fill('party')
  await expect(emojis(one).first()).toHaveAccessibleName(/party/)
  expect(await emojis(two).count()).toBeGreaterThan(await emojis(one).count())
  await emojis(one).first().focus()
  await page.keyboard.press('Enter')
  expect((await heard()).length).toBe(1)
  await field.fill('nothing like it')
  await expect(emojis(one)).toHaveCount(0)
}, { events: ['rfr-emoji-select'] })

drive('emoji-picker', 'has tabs that are walked with the arrow keys', async ({ page, one, two }) => {
  const tab = (name: string) => one.getByRole('tab', { name })
  const chosen = (copy: typeof one) => copy.getByRole('tab', { selected: true })
  const first = await chosen(two).getAttribute('aria-label')
  await expect(one.locator('[role=tab][tabindex="0"]')).toHaveCount(1)
  await chosen(one).focus()
  await page.keyboard.press('End')
  await expect(tab('Stickers')).toBeFocused()
  await expect(tab('Stickers')).toHaveAttribute('aria-selected', 'true')
  await page.keyboard.press('ArrowRight')
  await expect(one.getByRole('tab').first()).toBeFocused()
  await page.keyboard.press('ArrowRight')
  await expect(one.getByRole('tab').nth(1)).toHaveAttribute('aria-selected', 'true')
  await expect(one.locator('[role=tab][tabindex="0"]')).toBeFocused()
  await expect(chosen(two)).toHaveAttribute('aria-label', first!)
})

drive('emoji-picker', 'has emoji that are walked with the arrow keys', async ({ page, one, heard }) => {
  const emojis = one.getByRole('grid').getByRole('button')
  const stop = one.locator('[data-rfr-emoji-panel] button[tabindex="0"]')
  await one.getByRole('tab', { selected: true }).focus()
  await page.keyboard.press('Tab')
  // The first of those used last, which stand over the others.
  await expect(stop).toHaveCount(1)
  await expect(stop).toBeFocused()
  await page.keyboard.press('ArrowDown')
  await expect(emojis.first()).toBeFocused()
  // The panel grows a little as it opens; where a cell stands is only right after that.
  await one.evaluate((element) => Promise.all(element.getAnimations({ subtree: true }).map((animation) => animation.finished.catch(() => undefined))))
  await page.keyboard.press('End')
  await page.keyboard.press('ArrowRight')
  const second = (await stop.boundingBox())!
  await page.keyboard.press('ArrowUp')
  await expect(emojis.first()).toBeFocused()
  const first = (await emojis.first().boundingBox())!
  expect(second.x).toBeCloseTo(first.x, 0)

  await page.keyboard.press('Control+End')
  await expect(emojis.last()).toBeFocused()
  await page.keyboard.press('Tab')
  await expect(emojis.last()).not.toBeFocused()
  await page.keyboard.press('Shift+Tab')
  await expect(emojis.last()).toBeFocused()

  await page.keyboard.press('Enter')
  expect((await heard()).length).toBe(1)
  // It now stands with those used last as well, and the keyboard has not moved.
  await expect(emojis.last()).toBeFocused()
  await expect(stop).toHaveCount(1)
}, { events: ['rfr-emoji-select'] })

drive('rich-editor', 'is typed in and made bold', async ({ page, one, two }) => {
  const field = one.locator('[contenteditable=true]')
  await field.click()
  await page.keyboard.press('ControlOrMeta+A')
  await page.keyboard.type('Fresh rolls')
  await expect(field).toHaveText('Fresh rolls')
  await page.keyboard.press('ControlOrMeta+A')
  await one.getByRole('button', { name: 'Bold' }).click()
  await expect(field.locator('strong, b')).toHaveText('Fresh rolls')
  await expect(one.locator('input[name=note], textarea[name=note]')).toHaveValue(/<(strong|b)>Fresh rolls/)
  await expect(one.getByRole('button', { name: 'Bold' })).toHaveAttribute('aria-pressed', 'true')
  await expect(two.locator('[contenteditable=true]')).toContainText('Two loaves')
})

drive('rich-editor', 'links the selected words, changes the address and takes it away', async ({ page, one }) => {
  const field = one.locator('[contenteditable=true]')
  const link = one.getByRole('button', { name: 'Link' })
  const address = one.getByRole('textbox', { name: 'Link address' })
  await field.click()
  await page.keyboard.press('ControlOrMeta+A')
  await page.keyboard.type('Fresh rolls')
  await page.keyboard.press('ControlOrMeta+A')
  await link.click()
  await expect(link).toHaveAttribute('aria-expanded', 'true')
  await expect(address).toBeFocused()
  await expect(one.getByRole('button', { name: 'Remove' })).toBeHidden()

  await address.fill('javascript:alert(1)')
  await address.press('Enter')
  await expect(address).toHaveAttribute('aria-invalid', 'true')
  await address.fill('example.com')
  await address.press('Enter')
  await expect(address).toBeHidden()
  await expect(field).toBeFocused()
  await expect(field.locator('a')).toHaveText('Fresh rolls')
  await expect(field.locator('a')).toHaveAttribute('href', 'https://example.com')
  await expect(link).toHaveAttribute('aria-pressed', 'true')

  await link.press('Enter')
  await expect(address).toHaveValue('https://example.com')
  await address.press('Escape')
  await expect(address).toBeHidden()
  await expect(field.locator('a')).toHaveCount(1)
  await link.click()
  await one.getByRole('button', { name: 'Remove' }).click()
  await expect(field.locator('a')).toHaveCount(0)
  await expect(field).toHaveText('Fresh rolls')
})

drive('rich-editor', 'makes a numbered list and leaves it again', async ({ page, one }) => {
  const field = one.locator('[contenteditable=true]')
  const numbered = one.getByRole('button', { name: 'Numbered List' })
  await field.click()
  await numbered.click()
  await expect(field.locator('ol > li')).toHaveCount(1)
  await expect(numbered).toHaveAttribute('aria-pressed', 'true')
  await expect(one.locator('input[name=note]')).toHaveValue(/<ol>/)
  await page.keyboard.press('End')
  await numbered.click()
  await expect(field.locator('ol')).toHaveCount(0)
  await expect(numbered).toHaveAttribute('aria-pressed', 'false')
})

drive('video-player', 'has controls that work', async ({ one, two }) => {
  const mute = one.getByRole('button', { name: /mute/i })
  const before = await mute.getAttribute('aria-label')
  await mute.press('Enter')
  await expect(mute).not.toHaveAttribute('aria-label', before!)
  await expect(two.getByRole('button', { name: /mute/i })).toHaveAttribute('aria-label', before!)
})

drive('sidebar', 'shows and hides the children of an item', async ({ one, two }) => {
  const button = one.getByRole('button', { name: 'Projects' })
  const child = one.getByRole('link', { name: 'Archive' })
  await expect(child).toBeVisible()
  await button.click()
  await expect(button).toHaveAttribute('aria-expanded', 'false')
  await expect(child).toBeHidden()
  await expect(two.getByRole('link', { name: 'Archive' })).toBeVisible()
  await button.press('Enter')
  await expect(button).toHaveAttribute('aria-expanded', 'true')
  await expect(child).toBeVisible()
}, { example: 'child' })

drive('app-shell', 'opens and closes its drawer on a phone', async ({ page, one, two }) => {
  await page.setViewportSize({ width: 390, height: 740 })
  const toggle = one.getByRole('button', { name: 'Toggle sidebar' })
  const drawer = (copy: typeof one) => copy.locator('[data-rfr-shell-sidebar]')
  await expect(drawer(one)).toBeHidden()
  await toggle.press('Enter')
  await expect(toggle).toHaveAttribute('aria-expanded', 'true')
  await expect(drawer(one)).toBeVisible()
  await expect(drawer(two)).toBeHidden()
  await page.keyboard.press('Escape')
  await expect(drawer(one)).toBeHidden()
  await expect(toggle).toBeFocused()
  await toggle.press('Enter')
  await drawer(one).getByRole('link').first().focus()
  await page.keyboard.press('Escape')
  await expect(drawer(one)).toBeHidden()
  await expect(toggle).toBeFocused()
  await toggle.press('Enter')
  // Beside the drawer, which lies in its shell and not over the whole window.
  const shell = (await one.locator('[data-rfr-shell-overlay]').boundingBox())!
  await page.mouse.click(shell.x + shell.width - 10, shell.y + shell.height / 2)
  await expect(drawer(one)).toBeHidden()
  await expect(toggle).toBeFocused()
  await page.setViewportSize({ width: 1280, height: 740 })
  await expect(drawer(one)).toBeVisible()
  await expect(toggle).toBeHidden()
}, { example: 'app' })

drive('conversation', 'sends what is written and tells what is pressed', async ({ one, two, heard }) => {
  const field = one.getByRole('textbox', { name: 'Message' })
  const send = one.getByRole('button', { name: 'Send', exact: true })
  await expect(send).toBeDisabled()
  await field.fill('See you there')
  await field.press('ControlOrMeta+a')
  await one.getByRole('button', { name: /^Bold/ }).click()
  await expect(field).toHaveValue('**See you there**')
  await field.press('Shift+Enter')
  await field.press('Enter')
  await expect(field).toHaveValue('')
  await expect(send).toBeDisabled()
  await expect(two.getByRole('textbox', { name: 'Message' })).toHaveValue('')
  expect(await heard()).toEqual([['rfr:send', { content: '**See you there**', attachments: [] }]])

  await one.getByRole('button', { name: '🎉 1' }).click()
  await one.getByRole('button', { name: '1 reply' }).press('Enter')
  await one.getByRole('button', { name: 'Shopping Jan 15, 2026' }).click()
  await one.getByRole('button', { name: 'Delete Shopping' }).click()
  await one.getByRole('button', { name: '+ New chat' }).click()
  await one.getByRole('button', { name: 'Threads' }).click()
  await expect(one.getByRole('button', { name: 'Threads' })).toHaveAttribute('aria-pressed', 'true')
  await expect(one.getByRole('button', { name: 'Inline' })).toHaveAttribute('aria-pressed', 'false')
  expect((await heard()).map(([name]) => name)).toEqual([
    'rfr:react',
    'rfr:open-thread',
    'rfr:select-conversation',
    'rfr:delete-conversation',
    'rfr:new-conversation',
    'rfr:threading-mode',
  ])
}, { events: CHAT_EVENTS })

drive('conversation', 'edits, answers, deletes and reacts to a message', async ({ page, one, heard }) => {
  const message = one.getByRole('article', { name: 'Message from You' }).first()
  await message.hover()
  await message.getByRole('button', { name: 'Edit' }).click()
  const edit = one.getByRole('textbox', { name: 'Edit message' })
  await expect(edit).toBeFocused()
  await page.keyboard.press('Escape')
  await expect(edit).toHaveCount(0)
  await expect(message.getByRole('button', { name: 'Edit' })).toBeFocused()
  await page.keyboard.press('Enter')
  await edit.fill('Where to on Monday?')
  await page.keyboard.press('Enter')
  await expect(edit).toHaveCount(0)

  const react = message.getByRole('button', { name: 'React' })
  await react.press('Enter')
  await expect(react).toHaveAttribute('aria-expanded', 'true')
  await page.keyboard.press('Escape')
  await expect(message.getByRole('group', { name: 'Add a reaction' })).toHaveCount(0)
  await expect(react).toBeFocused()
  await react.click()
  await message.getByRole('group', { name: 'Add a reaction' }).getByRole('button', { name: '👀' }).click()
  await message.getByRole('button', { name: 'Reply' }).press('Enter')
  await message.getByRole('button', { name: 'Delete' }).press('Enter')
  const told = await heard()
  expect(told.map(([name]) => name)).toEqual(['rfr:edit-message', 'rfr:react', 'rfr:reply', 'rfr:delete-message'])
  expect(told[0][1]).toMatchObject({ content: 'Where to on Monday?' })
  expect(told[1][1]).toMatchObject({ emoji: '👀' })
}, { events: CHAT_EVENTS })

drive('conversation', 'takes a file and lets go of it', async ({ page, one, heard }) => {
  const chooser = page.waitForEvent('filechooser')
  await one.getByRole('button', { name: 'Attach image or GIF' }).click()
  await (await chooser).setFiles({ name: 'map.png', mimeType: 'image/png', buffer: Buffer.from('map') })
  const send = one.getByRole('button', { name: 'Send', exact: true })
  await expect(send).toBeEnabled()
  await one.getByRole('button', { name: 'Remove map.png' }).press('Enter')
  await expect(send).toBeDisabled()
  await expect(one.getByRole('textbox', { name: 'Message' })).toBeFocused()
  expect(await heard()).toEqual([])
}, { example: 'plain', events: CHAT_EVENTS })

drive('composer', 'sends what is written', async ({ page, one, two, heard }) => {
  const field = one.getByRole('textbox', { name: 'Message' })
  const send = one.getByRole('button', { name: 'Send' })
  await expect(send).toBeDisabled()
  await field.pressSequentially('On my way')
  await expect(send).toBeEnabled()
  await expect(two.getByRole('button', { name: 'Send' })).toBeDisabled()
  await page.keyboard.press('Tab')
  await expect(send).toBeFocused()
  await page.keyboard.press('Enter')
  const [[, told], ...more] = await heard()
  expect(told).toMatchObject({ plainText: 'On my way' })
  expect(more).toEqual([])
}, { events: ['refraction:submit'] })

drive('composer', 'sends with Enter, and starts a new line with Shift and Enter', async ({ page, one, heard }) => {
  const field = one.getByRole('textbox', { name: 'Message' })
  await field.pressSequentially('On my')
  await page.keyboard.press('Shift+Enter')
  await page.keyboard.type('way')
  await expect(field).toHaveValue('On my\nway')
  expect(await heard()).toEqual([])
  await page.keyboard.press('Enter')
  const [[, told], ...more] = await heard()
  expect(told).toMatchObject({ plainText: 'On my\nway' })
  expect(more).toEqual([])
}, { events: ['refraction:submit'] })

test.describe('with a finger', () => {
  test.use({ hasTouch: true, isMobile: true })

  drive('composer', 'keeps Enter for a new line', async ({ page, one, heard }) => {
    const field = one.getByRole('textbox', { name: 'Message' })
    await field.pressSequentially('On my')
    await page.keyboard.press('Enter')
    await expect(field).toHaveValue('On my\n')
    expect(await heard()).toEqual([])
  }, { events: ['refraction:submit'] })
})

drive('markdown-renderer', 'puts the pictures of emoji in the text, and leaves code alone', async ({ one }) => {
  await expect(one.locator('strong img')).toBeVisible()
  await expect(one.locator('code')).toHaveText('code 🔥')
  await expect(one.locator('code img')).toHaveCount(0)
}, { example: 'emoji' })

drive('mascot', 'blinks', async ({ page, one }) => {
  const mascot = one.getByRole('img', { name: 'Mascot, thinking' })
  await expect(mascot.locator('.mascot-face-think')).toBeVisible()
  await expect(mascot.locator('.mascot-face-blinking')).toBeHidden()
  // A blink is too short to be looked for, so the page notes which face it shows.
  const blink = mascot.evaluate((svg) => new Promise<boolean[]>((done) => {
    const isOpen: boolean[] = []
    new MutationObserver(() => {
      const [open, closed] = ['think', 'blinking'].map((face) => getComputedStyle(svg.querySelector(`.mascot-face-${face}`)!).display !== 'none')
      if (open !== closed) isOpen.push(open)
      if (isOpen.length === 2) done(isOpen)
    }).observe(svg, { attributeFilter: ['data-blinking'] })
  }))
  await page.clock.runFor(5000)
  expect(await blink).toEqual([false, true])
}, { example: 'thinking', before: (page) => page.clock.install() })

drive('terminal', 'is a tab stop while there is something to scroll to', async ({ one, two }) => {
  for (const copy of [one, two])
    await expect(copy.locator('[data-rfr-terminal-tabstop]')).toHaveAttribute('tabindex', '0')
}, { example: 'scrolls' })

drive('terminal', 'is no tab stop while all of it shows', async ({ one, two }) => {
  for (const copy of [one, two])
    await expect(copy.locator('[data-rfr-terminal-tabstop]')).not.toHaveAttribute('tabindex')
}, { example: 'fits' })

drive('brand-network-cell', 'draws a wide glyph small enough for its box', async ({ one, two }) => {
  for (const copy of [one, two]) {
    const glyph = copy.locator('[data-rfr-brand-glyph]')
    await expect(glyph).toHaveAttribute('style', /scale\(0\.\d+\)/)
    const [text, box] = [await glyph.boundingBox(), await glyph.locator('..').boundingBox()]
    expect(text!.width).toBeLessThanOrEqual(box!.width)
  }
}, { example: 'wide' })
