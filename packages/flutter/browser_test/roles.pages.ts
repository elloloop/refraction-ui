// What a screen reader is told: the roles, names and states in the page.
import { expect, test } from '@playwright/test';
import { show, tabTo } from './support';

test('tabs', async ({ page }) => {
  await show(page, 'tabs', 'basic');
  await expect(page.getByRole('tablist')).toHaveCount(1);
  await expect(page.getByRole('tab')).toHaveCount(3);
  const first = page.getByRole('tab', { name: 'Account' });
  const second = page.getByRole('tab', { name: 'Password' });
  await expect(first).toHaveAttribute('aria-selected', 'true');
  await expect(second).toHaveAttribute('aria-selected', 'false');
  await expect(page.getByRole('tabpanel', { name: 'Account' })).toBeVisible();
  await tabTo(page, first);
  await page.keyboard.press('ArrowRight');
  await expect(second).toHaveAttribute('aria-selected', 'true');
  await expect(page.getByRole('tabpanel', { name: 'Password' })).toBeVisible();
});

test('checkboxes', async ({ page }) => {
  await show(page, 'checkbox', 'states');
  const box = (name: string) => page.getByRole('checkbox', { name, exact: true });
  await expect(box('Unchecked')).toHaveAttribute('aria-checked', 'false');
  await expect(box('Checked')).toHaveAttribute('aria-checked', 'true');
  await expect(box('Disabled')).toHaveAttribute('aria-disabled', 'true');
  await tabTo(page, box('Unchecked'));
  await page.keyboard.press('Space');
  await expect(box('Unchecked')).toHaveAttribute('aria-checked', 'true');
});

// Flutter's web engine writes `false` for a mixed checkbox, also for Material's own.
test.fixme('a mixed checkbox', async ({ page }) => {
  await show(page, 'checkbox', 'states');
  await expect(page.getByRole('checkbox', { name: 'Mixed', exact: true }))
    .toHaveAttribute('aria-checked', 'mixed');
});

test('a slider moves one step for one press of an arrow', async ({ page }) => {
  await show(page, 'slider', 'basic');
  const slider = page.getByLabel('Volume').getByRole('slider');
  await expect(slider).toHaveAttribute('aria-valuetext', '40');
  await tabTo(page, slider);
  // The browser's own range input must not add a step of its own.
  await page.keyboard.press('ArrowRight');
  await expect(slider).toHaveAttribute('aria-valuetext', '41');
  await page.keyboard.press('ArrowLeft');
  await expect(slider).toHaveAttribute('aria-valuetext', '40');
});

test('a field with an error is invalid and says why', async ({ page }) => {
  await show(page, 'form', 'signup');
  const name = page.getByRole('textbox', { name: /^Name/ });
  await name.waitFor();
  await expect(name).not.toHaveAttribute('aria-invalid', 'true');
  await page.getByRole('button', { name: 'Create account' }).click();
  await expect(name).toHaveAttribute('aria-invalid', 'true');
  await expect(page.getByRole('alert', { name: 'Enter your name.' })).toHaveCount(1);
});

test('a table of contents', async ({ page }) => {
  await show(page, 'table-of-contents', 'basic');
  const contents = page.getByRole('navigation', { name: 'Table of contents' });
  await expect(contents.getByRole('list')).toHaveCount(1);
  await expect(contents.getByRole('listitem')).toHaveCount(3);
  await expect(contents.getByRole('link', { name: 'Introduction' }))
    .toHaveAttribute('aria-current', 'true');
});

test('a navigation bar and breadcrumbs are navigation by name', async ({ page }) => {
  await show(page, 'navbar', 'full');
  const bar = page.getByRole('navigation', { name: 'Main navigation' });
  await expect(bar.getByRole('listitem')).toHaveCount(3);
  await expect(bar.getByRole('link', { name: 'Docs' })).toHaveAttribute('aria-current', 'true');
  await show(page, 'breadcrumbs', 'basic');
  const trail = page.getByRole('navigation', { name: 'Breadcrumb' });
  await expect(trail.getByRole('listitem')).toHaveCount(3);
});
