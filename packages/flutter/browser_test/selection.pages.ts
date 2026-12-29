import { expect, test } from '@playwright/test';
import { show } from './support';

test('words can be selected with the mouse and copied', async ({ page, context }) => {
  await context.grantPermissions(['clipboard-read', 'clipboard-write']);
  await show(page, 'markup-text', 'marks');
  const words = page.getByText(/to keep it/).first();
  await words.waitFor();
  const box = (await words.boundingBox())!;
  await page.evaluate(() => navigator.clipboard.writeText(''));
  // From before the first letter to past the last one.
  await page.mouse.move(box.x + 1, box.y + 8);
  await page.mouse.down();
  await page.mouse.move(box.x + box.width + 4, box.y + box.height - 4, { steps: 12 });
  await page.mouse.up();
  await page.keyboard.press('ControlOrMeta+C');
  await expect
    .poll(() => page.evaluate(() => navigator.clipboard.readText()))
    .toContain('to keep it');
});
