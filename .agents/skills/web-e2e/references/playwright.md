# Playwright — referência

Confirme a versão e as convenções no perfil (seção 8) e no `playwright.config.*` do projeto.

- **Esperas**: o Playwright espera sozinho (auto-wait) antes de cada ação. Não use `page.waitForTimeout`. Para condições: `await expect(locator).toBeVisible()` (asserts "web-first" com retry), `page.waitForResponse(...)`, `page.waitForURL(...)`.
- **Locators**: `page.getByRole('button', { name: 'Entrar' })`, `getByLabel`, `getByTestId` (configure `testIdAttribute` se o projeto usa `data-cy`/`data-test`). Locators são lazy e reavaliados: guarde o locator, não o elemento.
- **Fixtures**: estenda `test` com `test.extend({...})` para Page Objects e massa; evite `beforeAll` com estado compartilhado.
- **Autenticação**: gere `storageState` uma vez (projeto `setup` ou `globalSetup`) e reutilize; não faça login por UI em todo teste.
- **Config** (`playwright.config.*`): `baseURL` por ambiente (`process.env`), `retries` baixo e só em CI, `trace: 'on-first-retry'`, `screenshot: 'only-on-failure'`, `forbidOnly: !!process.env.CI` (bloqueia `test.only` no CI), `workers`/`fullyParallel` conforme o isolamento.
- **Page Object (TS)**:
```ts
import { type Page, type Locator } from '@playwright/test';
export class LoginPage {
  readonly email: Locator; readonly senha: Locator; readonly entrar: Locator; readonly erro: Locator;
  constructor(private readonly page: Page) {
    this.email = page.getByLabel('E-mail');
    this.senha = page.getByLabel('Senha');
    this.entrar = page.getByRole('button', { name: 'Entrar' });
    this.erro = page.getByRole('alert');
  }
  async fazerLogin(email: string, senha: string) {
    await this.email.fill(email); await this.senha.fill(senha); await this.entrar.click();
  }
}
```
- **Teste**: `await expect(login.erro).toHaveText('E-mail ou senha inválidos');` (assert no teste).
- **Rede**: `page.route()` para simular só terceiros; dados do próprio sistema preparados via API (`request` fixture).
- **Execução**: `npx playwright test --grep @smoke`; relatório `npx playwright show-report`; depuração local `--debug`/`--ui` (nunca commitar `page.pause()`).
