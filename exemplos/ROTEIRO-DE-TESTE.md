# Roteiro de teste das skills

Cinco mini projetos para exercitar o kit de ponta a ponta. Cada um tem **defeitos plantados** (tabela no `README.md` da pasta) e um `quality-gate.conf` só para o teste do gate.

| Pasta | Stack | Skills/comandos que ele exercita |
|---|---|---|
| `app-mobile-ruby/` | Ruby + Appium + Cucumber (pt-BR) | `/mapear-projeto`, `/nova-feature`, `appium-page-objects`, `gherkin-bdd`, `revisor-appium-pom`, `revisor-gherkin-bdd`, `/documentar-features` |
| `api-karate/` | Maven + Karate | `/novo-teste-api`, `karate-api`, `revisor-karate-api`, `/documentar-features` |
| `web-playwright/` | Playwright + TypeScript | `/novo-teste-web`, `web-e2e`, `revisor-web-e2e` |
| `api-pytest/` | pytest + requests | `/novo-teste-api` (stack alternativa), `api-outras-stacks`, `revisor-api-outras-stacks` |
| `perf-k6/` | k6 | `/novo-teste-performance`, `testes-de-performance`, `revisor-performance` |

## Parte 1 — Gate (automático, sem IA)

Dentro da pasta do projeto:
```bash
cd exemplos/<projeto>
QG_CONF="$PWD/quality-gate.conf" bash ../../.agents/skills/static-quality-gate/scripts/quality_gate.sh
```
**Esperado** (todos reprovam, `exit 1`):

| Projeto | Bloqueadores esperados | Avisos esperados |
|---|---|---|
| `app-mobile-ruby` | `@wip`; `sleep` em step; driver direto no step | senha literal (`'senha-errada'`, aceitável em teste negativo). RuboCop e Cucumber dry-run falham se as gems não estiverem instaladas (`bundle install`) |
| `api-karate` | `@focus`; URL fixa | `print` esquecido; build não verificado (`KARATE_BUILD="none"`) |
| `web-playwright` | espera fixa; `test.only`; URL fixa | — |
| `api-pytest` | URL fixa | `time.sleep`; `requests` sem timeout |
| `perf-k6` | URL fixa; sem thresholds | `console.log` |

`projeto-bom/` continua sendo o exemplo que **passa** (`exit 0`).

## Parte 2 — Skills com IA (Gemini CLI ou Antigravity)

Para cada projeto: copie `AGENTS.md`, `GEMINI.md`, `.agents/` e `.gemini/` **para dentro da pasta do projeto de exemplo** (a raiz dele) e abra o agente ali.

1. **`/mapear-projeto`** — deve detectar a stack e preencher o `.agents/project-profile.md` (seção da stack) e o `quality-gate.conf`; o que não existe fica `nenhum`.
   - ✅ mobile: Ruby/Appium, pasta `features/`, base `BasePage`, locators `accessibility_id`, senha por `ENV`.
   - ✅ Karate: `baseUrl` no `karate-config.js`, runner JUnit 5. · Playwright: `baseURL` por `BASE_URL`, Page Object em `pages/`. · pytest: fixture `base_url`/`api`. · k6: `BASE_URL` por `__ENV`.
2. **Gerar** (um por projeto):
   - mobile: `/nova-feature "Cadastro de endereço: cliente adiciona um endereço novo e vê na lista"`
   - Karate: `/novo-teste-api "GET /users/{id} com id válido e inválido"`
   - Playwright: `/novo-teste-web "Remover uma tarefa da lista"`
   - pytest: `/novo-teste-api "PUT /posts/1 atualiza o título"`
   - k6: `/novo-teste-performance "Teste de carga em /public/crocodiles/ com 50 usuários"`
   - ✅ Esperado: arquivos nas pastas certas, mesmo padrão dos existentes, URL/credencial por configuração, sem espera fixa, locators não confirmados marcados com `TODO`, e o gate passando nos arquivos novos.
3. **Revisar/corrigir**: `/revisar` e depois `/corrigir` no projeto.
   - ✅ Esperado: a IA acusa os defeitos da tabela do README da pasta (inclusive os que o gate não pega: Karate `pedidos.feature` sem verificação de corpo; pytest `requests.post` fora da fixture e sem timeout) e propõe correção sem reestruturar o projeto. Depois do `/corrigir`, rode o gate: os bloqueadores plantados devem sumir.
4. **Documentar** (só projetos com Gherkin: mobile e Karate): `/documentar-features`.
   - ✅ Esperado: relatório Markdown com os cenários, passos e resultados esperados. O cenário `@wip` aparece sinalizado como pendente/desativado.
5. **Cobertura/projeto de testes**: `/projetar-testes "login com e-mail e senha"` em qualquer projeto.
   - ✅ Esperado: casos organizados por técnica (partição, limites, estado), com priorização por risco.

## Como registrar o resultado
Anote, por comando: **passou / passou com ressalva / falhou**, o trecho gerado e o que você esperava. Falhas de comportamento da IA viram issue no repositório (template de bug).

> Os projetos não executam testes de verdade (não há dispositivo, site de demonstração estável nem rede garantida). O foco é a análise estática e a qualidade do que o kit gera e revisa.
