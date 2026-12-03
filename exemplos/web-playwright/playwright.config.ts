import { defineConfig } from '@playwright/test';

export default defineConfig({
  testDir: './tests',
  retries: 1,
  use: { baseURL: process.env.BASE_URL ?? 'https://demo.playwright.dev', trace: 'on-first-retry' },
});
