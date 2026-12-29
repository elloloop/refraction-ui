import { expect, test, type Page } from '@playwright/test';
import { show, tabTo } from './support';

test.describe('right to left', () => {
  test('a navigation bar runs from the right', async ({ page }) => {
    await show(page, 'navbar', 'rtl');
    const home = (await page.getByRole('link', { name: 'Home' }).boundingBox())!;
    const pricing = (await page.getByRole('link', { name: 'Pricing' }).boundingBox())!;
    expect(home.x).toBeGreaterThan(pricing.x);
  });

  test('the left arrow goes to the next tab', async ({ page }) => {
    await show(page, 'tabs', 'rtl');
    const first = page.getByRole('tab', { name: 'Account' });
    const second = page.getByRole('tab', { name: 'Password' });
    await first.waitFor();
    expect((await first.boundingBox())!.x).toBeGreaterThan((await second.boundingBox())!.x);
    await tabTo(page, first);
    await page.keyboard.press('ArrowLeft');
    await expect(second).toHaveAttribute('aria-selected', 'true');
  });

  test('the left arrow raises a slider', async ({ page }) => {
    await show(page, 'slider', 'rtl');
    const slider = page.getByLabel('עוצמה').getByRole('slider');
    await tabTo(page, slider);
    await page.keyboard.press('ArrowLeft');
    await expect(slider).toHaveAttribute('aria-valuetext', '31');
  });
});

/** One frame of a browser at 60 a second, in milliseconds. */
const frame = 16;

/**
 * Opens a sheet on a stopped clock and says whether it still moves after it has
 * first been drawn.
 */
async function sheetMoves(page: Page) {
  await page.clock.install();
  await show(page, 'sheet', 'right');
  const button = page.getByRole('button', { name: 'Filters' });
  await button.waitFor();
  await page.clock.pauseAt(Date.now() + 60_000);
  await button.click();
  const sheet = page.getByRole('dialog');
  // The engine holds a press back for a moment, so frames are stepped one by one.
  for (let i = 0; i < 40 && (await sheet.count()) === 0; i++) await page.clock.runFor(frame);
  await expect(sheet).toHaveCount(1);
  await page.clock.runFor(2 * frame);
  const first = await page.screenshot();
  await page.clock.runFor(1000);
  return !(await page.screenshot()).equals(first);
}

test('a sheet slides in', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'no-preference' });
  expect(await sheetMoves(page)).toBe(true);
});

test('with reduced motion a sheet is there at once', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'reduce' });
  expect(await sheetMoves(page)).toBe(false);
});
