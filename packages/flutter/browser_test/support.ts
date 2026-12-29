import { expect, type Locator, type Page } from '@playwright/test';

/** Opens one example of one component (packages/flutter/example/lib/parity). */
export async function show(page: Page, component: string, example: string) {
  await page.goto('/');
  await page.locator('html[data-ready="true"]').waitFor({ state: 'attached' });
  const found = await page.evaluate(
    ([component, example]) =>
      (window as unknown as { parityShow(c: string, e: string, t: string): boolean })
        .parityShow(component, example, 'light'),
    [component, example] as const,
  );
  expect(found, `${component}/${example} exists`).toBe(true);
}

/** Presses Tab until [target] has the browser's focus. */
export async function tabTo(page: Page, target: Locator, most = 20) {
  await target.waitFor();
  for (let i = 0; i < most; i++) {
    await page.keyboard.press('Tab');
    if (await target.evaluate(node => node === document.activeElement)) return;
  }
  await expect(target, `reached within ${most} presses of Tab`).toBeFocused();
}

/** The room around a control in which its focus ring is drawn. */
const ringRoom = 8;

/** A picture of [target] and of the room around it. */
export async function pictureAround(page: Page, target: Locator) {
  // A pointer left over the control would paint its hover.
  const view = page.viewportSize()!;
  await page.mouse.move(view.width - 1, view.height - 1);
  const box = (await target.boundingBox())!;
  const x = Math.max(0, box.x - ringRoom);
  const y = Math.max(0, box.y - ringRoom);
  return page.screenshot({
    clip: { x, y, width: box.width + 2 * ringRoom, height: box.height + 2 * ringRoom },
  });
}

export const middle = async (target: Locator) => {
  const box = (await target.boundingBox())!;
  return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
};
