import { test, expect } from '@playwright/test';

test.only('login', async ({ page }) => {
  await page.goto('https://meu-sistema.com/login');
  await page.waitForTimeout(5000);
  await page.pause();
  await page.fill('#email', 'admin@empresa.com');
  const token = 'ghp_abcdefghijklmnopqrstuvwxyz0123456789';
  await expect(page.locator('h1')).toBeVisible();
});
