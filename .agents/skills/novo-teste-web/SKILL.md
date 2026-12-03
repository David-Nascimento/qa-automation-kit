---
name: novo-teste-web
description: Cria teste web E2E (spec e Page Objects) para uma jornada, na ferramenta do projeto (Playwright, Cypress ou Selenium)
---

Leia `.agents/project-profile.md` (seção 8) e `.agents/quality-gate.conf`. Se o repositório não tem testes web (seção 8 `nenhum`/vazia ou `WEB_ROOT` vazio), diga isso e **pare**.

1. Procure o design de teste da história (perfil, seção 7). Se existir, parta dos casos `Web` + `Automatizar = Sim`; se não, e a história for nova, ofereça `/projetar-testes` antes.
2. Siga a skill `revisor-web-e2e` para criar o teste da jornada descrita pelo usuário, conforme a skill `web-e2e` e a ferramenta/convenções do perfil. Se o projeto escreve web em Gherkin (Cucumber/Behave), escreva a `.feature` com `revisor-gherkin` e os steps com `revisor-bdd-outras-linguagens`.
3. Reaproveite Page Objects, fixtures e steps existentes; liste o que é novo. Locators não confirmados ficam marcados com `TODO`.
4. Rode a skill `static-quality-gate` e informe o resultado.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:b5a1d6604f -->
