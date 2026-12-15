import { test, expect } from '@playwright/test'

// Real keyboard and clipboard in a real browser for what a coding agent's
// prompt box adds: a `!` mode, history walk and search, argument hints and
// collapsed pastes. EVIDENCE_DIR, when set, keeps a screenshot of each state.
const shot = async (page: import('@playwright/test').Page, name: string) => {
  const dir = process.env.EVIDENCE_DIR
  if (!dir) return
  // The box and the room above it, where its menus and the history search open.
  const box = (await page.locator('#agent').boundingBox())!
  const top = Math.max(0, box.y - 200)
  await page.screenshot({ path: `${dir}/${name}.png`, clip: { x: box.x, y: top, width: box.width, height: box.y + box.height - top } })
}

test('a leading ! is a shell command until Backspace on the empty field', async ({ page }) => {
  await page.goto('/agent')
  const field = page.getByRole('textbox', { name: 'Message' })
  await field.click()
  await page.keyboard.type('!git status')
  await expect(field).toHaveValue('git status')
  await expect(page.locator('[data-rfr-composer-prefix-mode="shell"]')).toContainText('Shell command')
  await shot(page, 'shell-mode')
  await page.keyboard.press('Enter')
  await expect(page.locator('#results')).toContainText('"mode": "shell"')
  await page.keyboard.type('!')
  await expect(field).toHaveAttribute('placeholder', 'Run a command in this folder')
  await page.keyboard.press('Backspace')
  await expect(page.locator('[data-rfr-composer-prefix-mode]')).toHaveCount(0)
  await expect(field).toHaveAttribute('placeholder', 'Ask Claude to do something in this folder')
})

test('ArrowUp and ArrowDown walk what was sent; Ctrl+R searches it', async ({ page }) => {
  await page.goto('/agent')
  const field = page.getByRole('textbox', { name: 'Message' })
  await field.click()
  await page.keyboard.type('draft')
  await page.keyboard.press('ArrowUp')
  await expect(field).toHaveValue('git status')
  await page.keyboard.press('ArrowUp')
  await expect(field).toHaveValue('Run the tests and fix what fails')
  await page.keyboard.press('ArrowDown')
  await page.keyboard.press('ArrowDown')
  await expect(field).toHaveValue('draft')
  await page.keyboard.press('Control+r')
  const search = page.getByRole('searchbox', { name: 'Search sent messages' })
  await expect(search).toBeFocused()
  await page.keyboard.type('tests')
  await shot(page, 'history-search')
  await page.keyboard.press('Enter')
  await expect(field).toHaveValue('Run the tests and fix what fails')
  await expect(field).toBeFocused()
})

test('a command shows its argument hint; a long paste collapses and is sent whole', async ({ page }) => {
  await page.goto('/agent')
  const field = page.getByRole('textbox', { name: 'Message' })
  await field.click()
  await page.keyboard.type('/rev')
  await page.keyboard.press('Enter')
  await expect(page.locator('[data-rfr-composer-hint]')).toHaveText(' <pull request>')
  await shot(page, 'argument-hint')
  await page.keyboard.type(' 42 ')
  await expect(page.locator('[data-rfr-composer-hint]')).toHaveCount(0)
  const long = Array.from({ length: 14 }, (_, i) => `at frame ${i} (src/app.tsx:${i + 1})`).join('\n')
  await field.evaluate((el, text) => {
    const transfer = new DataTransfer()
    transfer.setData('text/plain', text)
    el.dispatchEvent(new ClipboardEvent('paste', { bubbles: true, cancelable: true, clipboardData: transfer }))
  }, long)
  await expect(field).toHaveValue('/review 42 [Pasted text #1 +14 lines]')
  await shot(page, 'collapsed-paste')
  await page.keyboard.press('Enter')
  await expect(page.locator('#results')).toContainText('at frame 13 (src/app.tsx:14)')
})
