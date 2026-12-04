# Perfil do Projeto (gerado pelo scaffold da equipe)

> **Fonte da verdade do kit.** Agents, skills e o quality gate leem este arquivo antes de qualquer ação.
> Quando algo aqui contradiz um exemplo das skills, **este arquivo vence**.
> Preencha manualmente ou rode `/mapear-projeto` dentro do repositório para o assistente de IA preencher a partir do código real.
> Campos com `PREENCHER` ainda não foram confirmados: os agents devem perguntar em vez de supor.

Status: `PREENCHER` (rascunho | confirmado)
Scaffold/gerador: `PREENCHER` (nome do gerador, versão, link interno)

---

> Seções 2, 3 e 4 e 8 a 11 valem **`nenhum`** quando a stack não existe no repositório (ex.: projeto só Karate = seções 2 e 3 `nenhum`). Preencha só as stacks reais. Skills e revisores de cada stack **param** quando a seção correspondente é `nenhum`.

## 1. Arquivos gerados pelo scaffold (não reestruturar)
Liste pastas/arquivos que o scaffold cria e que **não devem ser movidos, renomeados ou reescritos** pelos agents.
- `PREENCHER`

## 2. Mobile — Ruby + Appium + Cucumber
| Item | Valor no projeto |
|---|---|
| Pasta raiz do Ruby (onde está o Gemfile) | `PREENCHER` |
| Pasta das features | `PREENCHER` |
| Organização das features (por domínio? por tela? por plataforma?) | `PREENCHER` |
| Pasta dos Page Objects | `PREENCHER` |
| Mecanismo das pages | `PREENCHER` (herança de classe base / helpers globais + bridge / outro) |
| Classe base das pages (nome e arquivo) ou helpers globais (ex.: `appiumCustom.rb`, `PageObjectBridge`) | `PREENCHER` (`nenhuma` se não houver herança) |
| Convenção de nomes de arquivos/classes/métodos | `PREENCHER` (snake_case / camelCase / PascalCase) |
| Padrão de nome de arquivo/classe da page | `PREENCHER` (ex.: `login_screen.rb` / `LoginScreen`) |
| Pasta dos step definitions | `PREENCHER` |
| Padrão de nome dos arquivos de steps | `PREENCHER` |
| Pasta de support (env, hooks, helpers) | `PREENCHER` |
| Como os steps acessam as pages | `PREENCHER` (ex.: `@login = LoginPage.new`, helper `page(LoginPage)`, módulo `Pages`, variável global) |
| Como os locators são declarados | `PREENCHER` (constantes, hash, YAML/JSON externo, métodos, `element :nome, id:`...) |
| Arquivo de locators separado? Onde? | `PREENCHER` |
| Locators por plataforma (Android/iOS) — como são resolvidos | `PREENCHER` |
| Métodos de espera disponíveis na base (nomes reais) | `PREENCHER` |
| Métodos de ação disponíveis na base (tocar, preencher, scroll, swipe...) | `PREENCHER` |
| Asserts: onde ficam e qual lib (RSpec `expect`, minitest, custom) | `PREENCHER` |
| Idioma dos nomes de métodos | `PREENCHER` (pt / en) |
| Massa de dados: formato e pasta | `PREENCHER` |
| Configuração de capabilities/ambientes: arquivo e variáveis | `PREENCHER` |
| Comando de execução local | `PREENCHER` |
| Linter Ruby configurado (rubocop? regras próprias?) | `PREENCHER` |
| Gems relevantes (appium_lib, appium_lib_core, rspec, cucumber, outras internas) | `PREENCHER` |

## 3. Gherkin
| Item | Valor no projeto |
|---|---|
| Palavras-chave das features mobile (`# language:`) | `PREENCHER` (pt ou en) |
| Idioma do texto dos passos | `PREENCHER` (pt / en — pode diferir das palavras-chave) |
| Narrativa obrigatória na Funcionalidade? Formato? | `PREENCHER` |
| Ator padrão nos passos | `PREENCHER` (ex.: "o usuário", "eu", persona) |
| Tags obrigatórias (ex.: id do card/Jira, squad, plataforma) | `PREENCHER` |
| Tags de execução (smoke, regressão...) — nomes exatos | `PREENCHER` |
| Tags proibidas na branch principal | `PREENCHER` (padrão: `@wip`, `@focus`) |
| Usa `Contexto`/`Background`? | `PREENCHER` |
| Usa `Regra`/`Rule`? | `PREENCHER` |
| Vínculo com ferramenta de gestão de teste (Xray, Zephyr, TestRail...) e formato de tag | `PREENCHER` |

## 4. API — Karate
| Item | Valor no projeto |
|---|---|
| Pasta raiz do projeto Karate (onde está o pom.xml / build.gradle) | `PREENCHER` |
| Build: Maven ou Gradle | `PREENCHER` |
| Versão do Karate | `PREENCHER` |
| Pasta das features | `PREENCHER` |
| Organização (por serviço? por recurso? por contrato?) | `PREENCHER` |
| Local e nome do `karate-config.js` | `PREENCHER` |
| Ambientes (`karate.env`) e onde ficam as URLs | `PREENCHER` |
| Autenticação: feature/JS utilitário (nome e caminho) | `PREENCHER` |
| Pasta e padrão de nome dos schemas | `PREENCHER` |
| Pasta e padrão de nome dos payloads/massa | `PREENCHER` |
| Utilitários JS/Java compartilhados | `PREENCHER` |
| Runner(s): classe, pacote, execução paralela | `PREENCHER` |
| Comando de execução local | `PREENCHER` |
| Idioma dos títulos de Feature/Scenario | `PREENCHER` |

## 5. Regras da equipe (não óbvias pelo código)
- `PREENCHER` (ex.: "todo cenário precisa da tag do card", "não usar Scenario Outline em smoke", "locator só por accessibility id")

## 6. Exemplos de referência no repositório
Arquivos que representam o padrão ideal e devem ser imitados.
- Page: `PREENCHER`
- Step: `PREENCHER`
- Feature mobile: `PREENCHER`
- Feature Karate: `PREENCHER`
- Schema: `PREENCHER`

## 7. Design de teste
| Item | Valor no projeto |
|---|---|
| Fonte dos requisitos (Jira, Confluence, Azure DevOps, Figma, Swagger/OpenAPI...) e como referenciar | `PREENCHER` |
| Formato do ID da história/card (usado em tags e nomes de arquivo) | `PREENCHER` (ex.: `PROJ-1234`) |
| Onde salvar o design de teste | `PREENCHER` (padrão do kit: `docs/design-de-teste/<slug>.md`) |
| Ferramenta de gestão de testes (Xray, Zephyr, TestRail, planilha...) e como casos se ligam a cenários | `PREENCHER` |
| Matriz de risco/prioridade da equipe (nomes e critérios de P1/P2/P3 ou equivalentes) | `PREENCHER` (padrão do kit: skill `design-de-teste`, passo 5) |
| Critério da equipe para o que entra em smoke / regressão | `PREENCHER` |
| Plataformas e versões de SO suportadas (para pairwise e checklist mobile) | `PREENCHER` |
| Ambientes de teste e massa disponíveis (afetam o que dá para automatizar) | `PREENCHER` |
| Definição de pronto (DoD) de teste do time | `PREENCHER` |
| Padrão do ID do caso de teste na tag do cenário (usado em `/documentar-features` via `--id-tag`) | `PREENCHER` (padrão do kit: `@CT123`) |
| Local do relatório de casos de teste | `PREENCHER` (padrão do kit: `docs/relatorio-testes/relatorio-features.md`) |

## 8. Web E2E (Playwright / Cypress / Selenium) — `nenhum` se não houver
| Item | Valor no projeto |
|---|---|
| Existe teste web neste repositório? | `PREENCHER` (`nenhum` encerra esta seção) |
| Ferramenta e versão | `PREENCHER` (playwright / cypress / selenium) |
| Linguagem e runner | `PREENCHER` (TS/JS, Java + JUnit/TestNG, Python + pytest...) |
| Pasta raiz (package.json / pom.xml / pyproject) | `PREENCHER` |
| Pasta dos testes/specs e padrão de nome | `PREENCHER` |
| Pasta dos Page Objects (ou custom commands) e padrão de nome | `PREENCHER` |
| Convenção de nomes (arquivos/classes/métodos) | `PREENCHER` |
| Atributo de teste nos locators (`data-testid`, `data-cy`, `data-test`...) | `PREENCHER` |
| Como declarar locators | `PREENCHER` |
| Autenticação: como a sessão é criada/reutilizada | `PREENCHER` |
| Massa de dados e como preparar estado (API, seed, fixtures) | `PREENCHER` |
| Configuração (baseURL, ambientes, timeouts, retries) — arquivo e variáveis | `PREENCHER` |
| Asserts: onde ficam (teste ou page) e qual lib | `PREENCHER` |
| Evidência na falha (screenshot/trace/vídeo) | `PREENCHER` |
| Usa Gherkin (Cucumber/Behave) para web? | `PREENCHER` (se sim, ver seção 11) |
| Comando de execução local e em CI | `PREENCHER` |
| Linter configurado (ESLint, Checkstyle, Ruff...) | `PREENCHER` |
| Navegadores/dispositivos alvo | `PREENCHER` |

## 9. API — outras stacks (REST Assured / Postman / pytest + requests) — `nenhum` se não houver
| Item | Valor no projeto |
|---|---|
| Existe teste de API fora do Karate? | `PREENCHER` (`nenhum` encerra esta seção) |
| Ferramenta e versão | `PREENCHER` (rest-assured / postman-newman / pytest-requests) |
| Linguagem e runner | `PREENCHER` |
| Pasta raiz e pasta dos testes/coleções | `PREENCHER` |
| Spec base / cliente / fixture de autenticação (arquivo) | `PREENCHER` |
| Pasta e padrão dos schemas/modelos | `PREENCHER` |
| Pasta e padrão da massa de dados | `PREENCHER` |
| Configuração por ambiente (arquivo, variáveis, environments Postman) | `PREENCHER` |
| Timeouts padrão | `PREENCHER` |
| Convenção de nomes e idioma dos nomes de teste | `PREENCHER` |
| Seleção de testes (tags/grupos/markers/pastas Postman) | `PREENCHER` |
| Comando de execução local e em CI; formato do relatório | `PREENCHER` |

## 10. Performance (k6 / JMeter) — `nenhum` se não houver
| Item | Valor no projeto |
|---|---|
| Existe teste de performance neste repositório? | `PREENCHER` (`nenhum` encerra esta seção) |
| Ferramenta e versão | `PREENCHER` (k6 / jmeter) |
| Pasta raiz e pasta dos scripts/planos | `PREENCHER` |
| Ambientes permitidos para carga (e proibidos) | `PREENCHER` |
| SLOs/metas da equipe (latência p95/p99, taxa de erro, vazão) por serviço | `PREENCHER` |
| Perfis de carga padrão (smoke, load, stress, soak) e volumes | `PREENCHER` |
| Massa de dados: formato, pasta, como é gerada | `PREENCHER` |
| Parametrização (variáveis `__ENV`/`-J`) e onde ficam | `PREENCHER` |
| Execução (comando, CI, gerador de carga/agentes) | `PREENCHER` |
| Destino dos resultados (arquivo, Grafana/Prometheus, relatório HTML) | `PREENCHER` |
| Quem aprova execuções em ambiente compartilhado | `PREENCHER` |

## 11. BDD em outras linguagens (Cucumber-JVM / Cucumber.js / Behave / pytest-bdd) — `nenhum` se não houver
| Item | Valor no projeto |
|---|---|
| Existe BDD fora de Ruby neste repositório? | `PREENCHER` (`nenhum` encerra esta seção) |
| Stack, linguagem e versão | `PREENCHER` (cucumber-jvm / cucumber-js / behave / pytest-bdd) |
| Para qual camada (web / API / mobile) | `PREENCHER` |
| Pasta das features e dos steps | `PREENCHER` |
| Padrão de nome dos arquivos de steps | `PREENCHER` |
| Contexto compartilhado (DI / World / context / fixtures) — arquivo | `PREENCHER` |
| Hooks (arquivo) e o que fazem | `PREENCHER` |
| Runner/configuração (arquivo) | `PREENCHER` |
| Comando de execução, dry-run e filtro por tag | `PREENCHER` |
| Palavras-chave do Gherkin e idioma dos passos | `PREENCHER` (mesma regra da seção 3) |
| Tags obrigatórias e proibidas | `PREENCHER` (padrão: seção 3) |
