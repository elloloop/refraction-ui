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
    // Flutter takes the focus over in its next frame.
    await page.evaluate(
      () => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done))),
    );
    // Faster than anybody types. Keys that come within one frame can get lost:
    // Flutter gives the page a new input as the field goes from box to box.
    await page.keyboard.type('604318', { delay: 50 });
    await expect.poll(() => typed(page)).toBe('604318');
  });
}
