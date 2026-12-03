import { test, expect } from '@playwright/test';
import { TodoPage } from '../pages/todo.page';

test.describe('Lista de tarefas', () => {
  test('adiciona uma tarefa', async ({ page }) => {
    const todo = new TodoPage(page);
    await todo.abrir();
    await todo.adicionar('Comprar pão');
    await expect(todo.item('Comprar pão')).toBeVisible();
  });

  test.only('conclui uma tarefa', async ({ page }) => {
    const todo = new TodoPage(page);
    await page.goto('https://demo.playwright.dev/todomvc');
    await todo.adicionar('Pagar conta');
    await page.waitForTimeout(2000);
    await todo.concluir('Pagar conta');
    await expect(page.getByTestId('todo-item').first()).toHaveClass(/completed/);
  });
});
