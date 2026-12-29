// The text is drawn on a canvas, so the font cannot be read from the page: the
// shipped file must be asked for, and the picture must change without it.
import { expect, test, type Page } from '@playwright/test';
import { show } from './support';

async function picture(page: Page, component: string, example: string) {
  await show(page, component, example);
  // A late font is drawn a frame or more after the text is first laid out.
  await page.waitForLoadState('networkidle');
  await page.waitForTimeout(1000);
  return page.screenshot();
}

for (const { font, component, example } of [
  { font: 'Inter.ttf', component: 'tabs', example: 'basic' },
  { font: 'JetBrainsMono.ttf', component: 'code-block', example: 'basic' },
]) {
  test(`${font} is what the text is drawn with`, async ({ page }) => {
    const file = `**/assets/fonts/${font}`;
    const loaded = page.waitForResponse(response => response.url().endsWith(`/${font}`));
    const shipped = await picture(page, component, example);
    expect((await loaded).ok()).toBe(true);
    await page.route(file, route => route.fulfill({ status: 404 }));
    const without = await picture(page, component, example);
    expect(without.equals(shipped)).toBe(false);
  });
}
