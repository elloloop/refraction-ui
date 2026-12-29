import { expect, test, type Page } from '@playwright/test';
import { show } from './support';

const typed = (page: Page) =>
  page.evaluate(() => (document.activeElement as HTMLInputElement).value);

for (let round = 0; round < 3; round++) {
  test(`typing a one-time code fast loses nothing (${round + 1})`, async ({ page }) => {
    await show(page, 'otp-input', 'one');
    const first = page.getByRole('textbox', { name: 'Digit 1 of 6' });
    await first.click();
    await expect(first).toBeFocused();
    // No delay between the keys: faster than the frames are drawn.
    await page.keyboard.type('604318');
    await expect.poll(() => typed(page)).toBe('604318');
  });
}
