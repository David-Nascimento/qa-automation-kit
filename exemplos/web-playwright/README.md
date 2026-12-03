# web-playwright — projeto de exemplo (web E2E)

Mini projeto **Playwright + TypeScript** com Page Object e `baseURL` por variável. Serve para testar `/novo-teste-web`, `web-e2e` e `revisor-web-e2e`.

## Defeitos plantados
| # | Onde | Problema | Regra |
|---|---|---|---|
| 1 | `tests/todo.spec.ts` | `test.only` | foco em teste |
| 2 | `tests/todo.spec.ts` | `page.goto('https://demo...')` fixo | URL hardcoded |
| 3 | `tests/todo.spec.ts` | `waitForTimeout(2000)` | espera fixa |
