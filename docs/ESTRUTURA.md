# Estado atual do kit: estrutura, skills e fluxo

Inventário do kit como ele está hoje, com árvores em imagem para visualizar a estrutura. O README é a documentação de referência; este documento é o mapa.

## Resumo

| Item | Situação |
|---|---|
| Ferramentas de IA suportadas | Gemini CLI e Antigravity |
| Instruções do projeto | `AGENTS.md` (fonte única); `GEMINI.md` só importa com `@AGENTS.md` |
| Skills | **27** em `.agents/skills/<nome>/SKILL.md`: 10 de conhecimento, 8 de revisão e 9 só-comando (`documentar-features` é de conhecimento e também comando) |
| Comandos | **10** (`/nome`): no Antigravity invocam a skill; no Gemini CLI são `.gemini/commands/<nome>.toml`, que injetam o perfil e a skill de mesmo nome |
| Configuração do projeto | `.agents/project-profile.md` (fonte da verdade) e `.agents/quality-gate.conf` |
| Scripts | `quality_gate.sh` (quality gate estático) e `gerar_relatorio.rb` (relatório de casos a partir das `.feature`) |
| Frentes cobertas | Mobile (Ruby + Appium + Cucumber), API (Karate e outras stacks), Web E2E, Performance e BDD em outras linguagens |
| Não existe (ainda) | Camada para Claude Code (`CLAUDE.md`, `.claude/`), hooks automáticos (o pré-commit é só exemplo no README), servidor MCP e busca de conhecimento (RAG) |

> O inventário foi conferido contra os arquivos do repositório. O quality gate e os comandos não foram executados na geração deste documento.

## 1. Visão geral da estrutura

![Árvore geral do kit](img/01-arvore-geral.png)

- **Instruções (azul):** `AGENTS.md` define regras, hierarquia de decisão, princípios e conduta. O `GEMINI.md` existe só para o Gemini CLI encontrar o mesmo conteúdo.
- **Configuração (laranja):** o perfil descreve o projeto real (caminhos, classes base, convenções, exemplos de referência); o `.conf` diz ao gate onde procurar e quão rígido ser. **O perfil vence qualquer exemplo das skills.**
- **Skills (verde, roxo e turquesa):** conteúdo em Markdown, sem dependência de fornecedor de IA.
- **Comandos do Gemini CLI:** um `.toml` por comando, sem lógica própria; só injeta o perfil e a skill.

## 2. As 27 skills por tipo

![Skills por tipo](img/02-skills-por-tipo.png)

### Conhecimento (10): como escrever cada tipo de teste

| Skill | Para que serve |
|---|---|
| `design-de-teste` | Projeta testes a partir de requisitos com técnicas formais (partição, valor limite, tabela de decisão...); `references/tecnicas.md` |
| `gherkin-bdd` | Padrão de escrita Gherkin/BDD (mobile, web e Karate) |
| `appium-page-objects` | Padrão Ruby para Appium + Cucumber + Page Objects |
| `karate-api` | Padrão de testes de API com Karate (features, schemas, config, runner paralelo) |
| `web-e2e` | Web E2E com Page Objects: Playwright, Cypress e Selenium (`references/` por ferramenta) |
| `api-outras-stacks` | API com REST Assured, Postman/Newman e pytest + requests |
| `testes-de-performance` | Carga, estresse, pico e resistência com k6 e JMeter |
| `bdd-outras-linguagens` | Steps e hooks em Cucumber-JVM, Cucumber.js, Behave e pytest-bdd |
| `static-quality-gate` | Checagens estáticas antes de rodar no device ou na API; `scripts/quality_gate.sh` |
| `documentar-features` | Relatório de casos de teste em Markdown a partir das `.feature`; `scripts/gerar_relatorio.rb` e `exemplo/` |

### Revisão (8): papéis que diagnosticam e propõem

`revisor-qa-geral` (revisão completa antes de commit/PR; roda o gate e aplica as demais), `revisor-gherkin`, `revisor-appium-pom`, `revisor-karate-api`, `revisor-web-e2e`, `revisor-api-outras-stacks`, `revisor-performance` e `revisor-bdd-outras-linguagens`. Só alteram arquivos quando você pede.

### Comandos (10)

| Comando | O que faz |
|---|---|
| `/mapear-projeto` | Lê a estrutura gerada pelo scaffold e preenche o perfil e o `.conf` a partir do código real |
| `/projetar-testes` | Projeta os testes de uma história: técnicas, matriz de rastreabilidade, casos priorizados e decisão de camada |
| `/nova-feature` | Escreve uma feature Gherkin mobile no padrão, reaproveitando steps |
| `/novo-teste-api` | Cria testes de API (Karate, REST Assured, Postman ou pytest) com schema e massa |
| `/novo-teste-web` | Cria teste web E2E (spec e Page Objects) |
| `/novo-teste-performance` | Cria script k6 ou JMeter com thresholds e parametrização |
| `/revisar` | Roda o gate e a revisão completa nos arquivos alterados |
| `/corrigir` | Corrige os bloqueadores do gate e roda de novo até passar |
| `/revisar-cobertura` | Compara os testes existentes com um requisito e aponta lacunas, redundâncias e camada errada |
| `/documentar-features` | Gera o relatório de casos a partir de todas as features |

## 3. Mapa por frente

![Mapa por frente](img/03-mapa-por-frente.png)

Cada frente é habilitada por uma seção do perfil. Se a seção da stack (8 a 11) estiver `nenhum`, a stack **não existe** no repositório: a skill informa e para, sem criar estrutura nova.

## 4. Como o kit trabalha

![Fluxo do kit](img/04-fluxo.png)

Antes de qualquer tarefa o assistente lê `AGENTS.md`, o perfil, a skill da área (só a `references/` da ferramenta do projeto) e os exemplos de referência. Para uma história nova: `/projetar-testes` → `/nova-feature` ou `/novo-teste-*` → quality gate → `/revisar` → `/corrigir` se reprovar → PR.

## 5. Arquivos de configuração

**`.agents/project-profile.md`** (seções): 1 arquivos gerados pelo scaffold · 2 Mobile · 3 Gherkin · 4 API Karate · 5 regras da empresa · 6 exemplos de referência · 7 design de teste · 8 Web E2E · 9 API outras stacks · 10 Performance · 11 BDD em outras linguagens. As seções 8 a 11 valem `nenhum` quando a stack não existe.

**`.agents/quality-gate.conf`** (grupos de variáveis): Mobile (`RUBY_ROOT`, `FEATURES_DIRS`, `PAGES_DIRS`, `STEPS_DIRS`...) · API Karate (`KARATE_ROOT`...) · Web (`WEB_*`) · API outras stacks (`API_ALT_*`) · Performance (`PERF_*`) · regras (`FORBIDDEN_TAGS`, `ALLOW_XPATH`, `PUTS_POLICY`, `PAGE_ASSERTS`...) · segredos (`SECRETS_SCAN`, `SECRETS_POLICY`) · ferramentas externas (`GITLEAKS_*`, `AUDIT_POLICY`) · baseline (`BASELINE_FILE`).

## 6. Como atualizar as imagens

As imagens são geradas por scripts em [`img/fonte/`](img/fonte). Depois de mudar a estrutura do kit, ajuste os dados do script correspondente e rode:

```bash
bash docs/img/fonte/gerar.sh
```

Requer Python 3, Pillow e as fontes DejaVu (defina `FONT_DIR` se estiverem em outro lugar). A cada ajuste no kit, atualize também o README (regra do projeto).
