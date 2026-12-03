# Cucumber.js (JavaScript/TypeScript) — referência

- **Config**: `cucumber.js`/`cucumber.json` (ou `.cucumber-js`): `paths`, `require`/`import` (steps e support), `format`, `tags`, `worldParameters`. TypeScript via `ts-node`/`tsx` conforme o projeto.
- **World** = contexto do cenário (uma instância por cenário):
```ts
import { setWorldConstructor, World, IWorldOptions } from '@cucumber/cucumber';
export class MeuWorld extends World {
  page!: import('@playwright/test').Page;
  login!: LoginPage;
  constructor(options: IWorldOptions) { super(options); }
}
setWorldConstructor(MeuWorld);
```
- **Steps** (arrow functions **não** têm `this`; use `function` quando precisar do World):
```ts
import { Given, When, Then } from '@cucumber/cucumber';
import { expect } from '@playwright/test';

Given('que o cliente está na tela de login', async function (this: MeuWorld) {
  this.login = new LoginPage(this.page);
});
When('ele faz login com credenciais válidas', async function (this: MeuWorld) {
  const u = Massa.usuario('valido'); await this.login.fazerLogin(u.email, u.senha);
});
Then('ele deve ver a mensagem {string}', async function (this: MeuWorld, msg: string) {
  await expect(this.login.erro).toHaveText(msg);
});
```
- **Hooks**: `Before`/`After`/`BeforeAll`/`AfterAll`; abrir contexto/página no `Before`, fechar no `After`, anexar screenshot na falha (`this.attach(buffer, 'image/png')`).
- **Async**: todo step que faz I/O é `async` e dá `await`; promessa esquecida gera falso positivo.
- **Dry-run**: `npx cucumber-js --dry-run` lista steps indefinidos/ambíguos sem executar.
- **Paralelismo**: `--parallel N` (workers isolados); sem estado global entre cenários.
- **Evite**: `await new Promise(r => setTimeout(r, ms))` como espera, `console.log` de debug, `.only`/`@focus`.
