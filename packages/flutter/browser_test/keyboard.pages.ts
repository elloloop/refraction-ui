import { expect, test, type Page } from '@playwright/test';
import { middle, pictureAround, show, tabTo } from './support';

const inDialog = (page: Page) =>
  page.evaluate(() => !!document.activeElement?.closest('[role="dialog"]'));

for (const { component, example, trigger, name } of [
  { component: 'dialog', example: 'confirm', trigger: 'Delete project', name: 'Delete this project?' },
  { component: 'sheet', example: 'right', trigger: 'Filters', name: 'Filters' },
  { component: 'popover', example: 'form', trigger: 'Filter', name: 'Filter' },
]) {
  test(`Escape closes the ${component} and the focus goes back`, async ({ page }) => {
    await show(page, component, example);
    const button = page.getByRole('button', { name: trigger, exact: true });
    await tabTo(page, button);
    await page.keyboard.press('Enter');
    await expect(page.getByRole('dialog', { name })).toBeVisible();
    await page.keyboard.press('Escape');
    await expect(page.getByRole('dialog')).toHaveCount(0);
    await expect(button).toBeFocused();
  });
}

test('Tab stays in a dialog and reaches both of its actions', async ({ page }) => {
  await show(page, 'dialog', 'confirm');
  await page.getByRole('button', { name: 'Delete project' }).click();
  await expect(page.getByRole('dialog')).toBeVisible();
  await expect.poll(() => inDialog(page)).toBe(true);
  const reached = new Set<string>();
  for (let i = 0; i < 6; i++) {
    await page.keyboard.press('Tab');
    expect(await inDialog(page), `after ${i + 1} presses of Tab`).toBe(true);
    reached.add(await page.evaluate(() =>
      document.activeElement?.getAttribute('aria-label') ||
      document.activeElement?.textContent?.trim() || ''));
  }
  expect([...reached]).toEqual(expect.arrayContaining(['Cancel', 'Delete it']));
});

test('the focus of a dialog action can be seen', async ({ page }) => {
  await show(page, 'dialog', 'confirm');
  await page.getByRole('button', { name: 'Delete project' }).click();
  const action = page.getByRole('button', { name: 'Delete it' });
  await action.waitFor();
  await page.waitForTimeout(600);
  const resting = await pictureAround(page, action);
  await tabTo(page, action);
  await page.waitForTimeout(600);
  expect((await pictureAround(page, action)).equals(resting)).toBe(false);
});

test('Tab goes through a form in order, both ways, with visible focus', async ({ page }) => {
  await show(page, 'form', 'signup');
  const stops = [
    page.getByRole('textbox', { name: /^Name/ }),
    page.getByRole('textbox', { name: /^Email/ }),
    page.getByRole('textbox', { name: /^Nickname/ }),
    page.getByRole('button', { name: 'Create account' }),
  ];
  await stops[3].waitFor();
  const resting = await pictureAround(page, stops[3]);
  await tabTo(page, stops[0]);
  for (const next of stops.slice(1)) {
    await page.keyboard.press('Tab');
    await expect(next).toBeFocused();
  }
  await page.waitForTimeout(600);
  expect((await pictureAround(page, stops[3])).equals(resting)).toBe(false);
  for (const previous of stops.slice(0, -1).reverse()) {
    await page.keyboard.press('Shift+Tab');
    await expect(previous).toBeFocused();
  }
});

test('a menu is used with the keyboard alone', async ({ page }) => {
  await show(page, 'dropdown-menu', 'actions');
  const trigger = page.getByRole('button', { name: 'Actions' });
  await tabTo(page, trigger);
  await page.keyboard.press('Enter');
  await expect(page.getByRole('menu', { name: 'Actions' })).toBeVisible();
  const first = page.getByRole('menuitem', { name: /New copy/ });
  const second = page.getByRole('menuitem', { name: /Email/ });
  await expect(first).toBeFocused();
  await page.waitForTimeout(600);
  const marked = await pictureAround(page, first);
  await page.keyboard.press('ArrowDown');
  await expect(second).toBeFocused();
  await page.waitForTimeout(600);
  expect((await pictureAround(page, first)).equals(marked)).toBe(false);
  await page.keyboard.press('Escape');
  await expect(page.getByRole('menu')).toHaveCount(0);
  await expect(trigger).toBeFocused();
});

test('Escape closes a context menu', async ({ page }) => {
  await show(page, 'context-menu', 'actions');
  const area = page.getByText('Message', { exact: true });
  await area.waitFor();
  const { x, y } = await middle(area);
  await page.mouse.click(x, y, { button: 'right' });
  await expect(page.getByRole('menu', { name: 'Message actions' })).toBeVisible();
  await page.keyboard.press('Escape');
  await expect(page.getByRole('menu')).toHaveCount(0);
});

test('Escape closes the menu of a narrow navigation bar', async ({ page }) => {
  await show(page, 'navbar', 'compact');
  const link = page.getByRole('link', { name: 'Pricing' });
  const button = page.getByRole('button', { name: 'Menu', exact: true });
  await button.waitFor();
  await expect(link).toHaveCount(0);
  await button.click();
  await expect(link).toBeVisible();
  await page.keyboard.press('Escape');
  await expect(link).toHaveCount(0);
});

test('Escape closes an open rail', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 800 });
  await show(page, 'collapsible-rail', 'wide');
  await page.getByRole('button', { name: 'Open navigation' }).click();
  const shade = page.getByRole('button', { name: 'Close navigation' });
  await expect(shade).toBeVisible();
  await page.keyboard.press('Escape');
  await expect(shade).toHaveCount(0);
});
