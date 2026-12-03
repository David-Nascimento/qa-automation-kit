# Cypress — referência

Confirme a versão e as convenções no perfil (seção 8) e no `cypress.config.*`.

- **Esperas**: comandos têm retry automático. Não use `cy.wait(<ms>)`. Aguarde rede com alias: `cy.intercept('POST', '/api/pedidos').as('pedido'); ... cy.wait('@pedido')` (esperar um *alias* é correto; esperar um *número* não).
- **Seletores**: `cy.get('[data-cy=entrar]')` (ou o atributo do projeto); `cy.contains('button', 'Entrar')`. Evite classes de estilo e xpath.
- **Assíncrono**: Cypress enfileira comandos; não use `async/await` nem guarde retorno em variável comum — use `.then()`, aliases (`.as()`) e `cy.wrap`.
- **Page Objects**: em Cypress, funções/classes que retornam `cy.get(...)` ou executam comandos; ou *custom commands* (`Cypress.Commands.add`) para ações de negócio reutilizáveis. Siga o que o projeto já usa; não misture os dois estilos sem decisão.
- **Autenticação**: `cy.session()` para reutilizar login; preparar dados via `cy.request` (API), não pela UI.
- **Isolamento**: não dependa de estado de outro `it`; limpe/prepare em `beforeEach`.
- **Config**: `baseUrl` por ambiente (`Cypress.env`/variáveis), `retries` só em CI (`runMode`), `video`/`screenshotOnRunFailure` configurados, segredos via variável de ambiente (`CYPRESS_*`), nunca em `cypress.env.json` commitado.
- **Foco proibido**: `it.only`/`describe.only`; `cy.debug()`, `debugger` e `cy.pause()` fora da branch principal.
- **Execução**: `npx cypress run --spec "cypress/e2e/<dominio>/**" --env grepTags=@smoke` (se usar `@cypress/grep`).
