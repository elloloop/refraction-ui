import { expect, test, type Locator, type Page } from '@playwright/test';
import { show } from './support';

const links = [
  { component: 'link-card', example: 'full', name: /Documentation/, address: '#docs' },
  { component: 'table-of-contents', example: 'basic', name: 'Usage', address: '#usage' },
  { component: 'navbar', example: 'full', name: 'Pricing', address: '#pricing' },
  { component: 'breadcrumbs', example: 'basic', name: 'Projects', address: '#projects' },
  { component: 'footer', example: 'full', name: 'Pricing', address: '#pricing' },
];

/** Does [press] and returns the one tab that it opened. */
async function newTab(page: Page, press: () => Promise<void>) {
  const opened = page.context().waitForEvent('page');
  await press();
  const tab = await opened;
  await tab.waitForLoadState();
  // The browser and the app must not both open it.
  await page.waitForTimeout(500);
  expect(page.context().pages()).toHaveLength(2);
  return tab;
}

async function expectAnchor(link: Locator, address: string) {
  await expect(link).toHaveAttribute('href', new RegExp(`${address}$`));
  expect(await link.evaluate(node => node.tagName)).toBe('A');
}

for (const { component, example, name, address } of links) {
  test.describe(`${component} link`, () => {
    test('is an anchor with its address', async ({ page }) => {
      await show(page, component, example);
      await expectAnchor(page.getByRole('link', { name }).first(), address);
    });

    test('opens one new tab with the middle button', async ({ page }) => {
      await show(page, component, example);
      const link = page.getByRole('link', { name }).first();
      const here = page.url();
      const tab = await newTab(page, () => link.click({ button: 'middle' }));
      expect(tab.url()).toContain(address);
      expect(page.url()).toBe(here);
    });

    test('opens one new tab with the command or control key', async ({ page }) => {
      await show(page, component, example);
      const link = page.getByRole('link', { name }).first();
      const here = page.url();
      const tab = await newTab(page, () => link.click({ modifiers: ['ControlOrMeta'] }));
      expect(tab.url()).toContain(address);
      expect(page.url()).toBe(here);
    });
  });
}

test('a plain press of a link with a callback stays in the app', async ({ page }) => {
  await show(page, 'link-card', 'full');
  const here = page.url();
  await page.getByRole('link', { name: /Documentation/ }).click();
  await page.waitForTimeout(500);
  expect(page.url()).toBe(here);
  expect(page.context().pages()).toHaveLength(1);
});
