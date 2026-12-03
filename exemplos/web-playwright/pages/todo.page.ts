import { Page, expect } from '@playwright/test';

export class TodoPage {
  constructor(private readonly page: Page) {}

  async abrir() { await this.page.goto('/todomvc'); }

  async adicionar(texto: string) {
    await this.page.getByPlaceholder('What needs to be done?').fill(texto);
    await this.page.keyboard.press('Enter');
  }

  item(texto: string) { return this.page.getByTestId('todo-title').filter({ hasText: texto }); }

  async concluir(texto: string) {
    await this.page.getByTestId('todo-item').filter({ hasText: texto }).getByRole('checkbox').check();
  }
}
