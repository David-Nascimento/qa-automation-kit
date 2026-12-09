---
name: mapear-projeto
description: Lê a estrutura gerada pelo scaffold e preenche .agents/project-profile.md e .agents/quality-gate.conf a partir do código real
---

Mapeie a arquitetura REAL deste repositório (gerado pelo scaffold da equipe). Se o usuário informou uma pasta raiz, use-a; senão use a raiz do repositório.

Regras:
- Não suponha nada. Todo valor preenchido precisa vir de um arquivo que você leu; cite o caminho.
- Não altere nenhum arquivo fora de `.agents/`.
- O kit cobre várias stacks (Ruby/Appium, Karate, web, API alternativa, performance, BDD em outras linguagens); mapeie **só** o que existe no repositório.
- O que não puder ser descoberto pelo código (regra de equipe, ferramenta de gestão de testes) fica `PREENCHER` e vira pergunta no final.

Passos:
1. Liste a árvore (ignore `.git`, `node_modules`, `target`, `build`, `vendor`, `reports`) até 5 níveis.
2. Localize: `Gemfile`, `cucumber.yml`, `.rubocop.yml`, `features/`, `env.rb`, `hooks.rb`, as pastas reais de pages e steps (podem ser `pageObjects`, `steps`, `step_definitions`...), a classe base das pages **ou** os helpers globais/bridge (ex.: `appiumCustom.rb`, `PageObjectBridge`), `pom.xml`/`build.gradle`, `karate-config.js`, runners (`Runner.path`, `@Karate.Test`).
2b. Detecte **outras stacks** e, para cada uma que existir, siga as mesmas regras (ler código real, citar caminho):
   - Web: `playwright.config.*`, `cypress.config.*`, `package.json` com `@playwright/test`/`cypress`/`selenium-webdriver`, `pom.xml`/`requirements*` com Selenium → seção 8 e `WEB_*` no `.conf`.
   - API fora do Karate: dependência `rest-assured`, `*.postman_collection.json`, `pytest` + `requests`/`httpx` → seção 9 e `API_ALT_*`.
   - Performance: scripts que importam `k6/http`, arquivos `*.jmx` → seção 10 e `PERF_*`.
   - BDD fora de Ruby: `cucumber-java`/`cucumber-jvm`, `@cucumber/cucumber`, `behave`, `pytest-bdd` → seção 11.
   Stack ausente: seção = `nenhum` e a raiz correspondente vazia no `.conf`. Ferramenta e linguagem são **descobertas do repositório**, nunca presumidas.
3. Leia: a classe base, 2 pages, 2 arquivos de steps, `env.rb`, `hooks.rb`, 2 features mobile, `karate-config.js`, 2 features Karate, 1 schema, o runner.
4. Extraia as convenções: nomes de pastas e arquivos e **estilo (snake/camel/Pascal)**, se as pages **herdam** de uma base ou usam **helpers globais** (não assuma herança), como são instanciadas, formato dos locators, nomes reais dos métodos de espera/ação, **palavras-chave do Gherkin (`# language:`) separadas do idioma do texto dos passos**, tags mais frequentes, uso de Contexto/Background, formato de massa, auth no Karate.
5. Preencha `.agents/project-profile.md` (status `rascunho`) e **reescreva** `.agents/quality-gate.conf` de forma enxuta, **só com as stacks que o repositório tem**: mantenha as regras gerais e o bloco de cada stack encontrada com os caminhos reais (mobile: `RUBY_ROOT`, `FEATURES_DIRS`, `PAGES_DIRS`, `STEPS_DIRS`, `SUPPORT_DIRS`, `EXTRA_RUBY_DIRS`, `FILE_NAMING`, `PUTS_POLICY`; Karate: `KARATE_ROOT`, `KARATE_FEATURES_DIRS`, `KARATE_BUILD`; web, API alternativa e performance: suas raízes e pastas) e **apague** os blocos das stacks ausentes — um projeto só Karate não pode ficar com variável de Ruby. Anote `# Stacks mapeadas: <lista>` no topo do `.conf`. A seção 12 (agentes-qa-hub) não se deduz do código: se o perfil não a tiver, acrescente-a com o modelo de `.agents/integracao-agentes.md` e deixe `nenhum`, salvo se o usuário informar a pasta. Nas seções do perfil de stack ausente (2, 3, 4 e 8 a 11), escreva `nenhum`: a partir daí, **todas as skills, comandos e revisores usam somente o que o perfil lista**.
6. Rode `bash .agents/skills/static-quality-gate/scripts/quality_gate.sh` e reporte quantas falhas existem hoje (dívida legada), sem corrigir. Se houver dívida, **sugira** (não execute) congelá-la com `--baseline`, para o gate bloquear só problemas novos.
7. Responda neste formato fixo: **Arquitetura** (stacks encontradas; pastas, mecanismo das pages, idioma, nomes) · **Divergências** (tabela: item | skill assume | projeto real | ação feita) · **Dívida legada** (nº por regra) · **Perguntas pendentes** (só o que o código não revela).

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:42d231fefc -->
