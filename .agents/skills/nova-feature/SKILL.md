---
name: nova-feature
description: Escreve uma feature Gherkin nova (mobile) no padrão do projeto, reaproveitando steps existentes
---

Leia `.agents/project-profile.md` e `.agents/quality-gate.conf`. Se o repositório não tem mobile (seção 2 `nenhum`/vazia ou `RUBY_ROOT` vazio), diga isso e **pare**.

1. Procure o design de teste da história (perfil, seção 7; padrão `docs/design-de-teste/`). Se existir, parta dos casos `Mobile` + `Automatizar = Sim`. Se não existir e a história for nova, ofereça `/projetar-testes` antes (princípio 0 do `AGENTS.md`); se o usuário preferir seguir, siga.
2. Siga a skill `revisor-gherkin` em modo escrita para criar a feature descrita pelo usuário, aplicando a skill `gherkin-bdd` à risca e as convenções do perfil.
3. Reaproveite passos que já existem nos step definitions do projeto.
4. Liste os passos novos e, se o usuário confirmar, use a skill `revisor-appium-pom` para gerar steps e page.
5. Rode a skill `static-quality-gate` e informe o resultado. Se os steps novos ainda não foram implementados, avise que o `cucumber --dry-run` do gate vai acusar "indefinidos" até que existam.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:fcab1e4578 -->
