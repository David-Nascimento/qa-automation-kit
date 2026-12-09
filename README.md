# Kit de IA para Automação de Testes (Ruby/Appium, Karate, Web, API, Performance e BDD)

[![CI](https://github.com/David-Nascimento/qa-automation-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/David-Nascimento/qa-automation-kit/actions/workflows/ci.yml)
[![Licença: Proprietária](https://img.shields.io/badge/licen%C3%A7a-propriet%C3%A1ria-red.svg)](LICENSE)
[![Versão](https://img.shields.io/badge/vers%C3%A3o-1.3.0-blue.svg)](CHANGELOG.md)

> **Em 3 linhas:** 27 skills e 10 comandos para o Gemini CLI/Antigravity criarem e revisarem testes (mobile, API, web, performance) **no padrão do seu projeto**, com um *quality gate* em shell que reprova `sleep`, `@wip`, URL fixa e segredo vazado. Sem dependência de fornecedor: é só Markdown + 1 script shell + 1 Ruby.

> ⚠️ **Licença proprietária (a partir da v1.1.0).** Uso conforme o [LICENSE](LICENSE); cópia, redistribuição e uso para treinar IA exigem autorização do autor.

**Começo rápido** (na raiz do seu repositório de testes):
```bash
git clone --depth 1 https://github.com/David-Nascimento/qa-automation-kit /tmp/kit \
  && cp -r /tmp/kit/AGENTS.md /tmp/kit/GEMINI.md /tmp/kit/.agents /tmp/kit/.gemini . \
  && gemini   # depois: /mapear-projeto
```
Quer ver o gate funcionando antes? Veja [`exemplos/`](exemplos/README.md) (um projeto aprovado e um reprovado).


Skills e comandos em Markdown para **Gemini CLI** e **Antigravity** ajudarem a projetar, escrever, revisar e documentar testes, mantendo o projeto no padrão da sua equipe, com Gherkin bem escrito e sem falhas estáticas. Cobre mobile (Ruby + Appium), API (Karate, REST Assured, Postman, pytest), web E2E (Playwright, Cypress, Selenium), performance (k6, JMeter) e BDD em outras linguagens (Cucumber-JVM, Cucumber.js, Behave, pytest-bdd): o repositório usa **só as stacks que tem**, declaradas no perfil. Tudo é Markdown, um script shell e um script Ruby: independe de fornecedor de IA.

> **Com pressa?** Leia o [GUIA-RAPIDO.md](GUIA-RAPIDO.md): recomendações e rotina diária numa página. Exemplos de saída de cada comando: [docs/EXEMPLOS.md](docs/EXEMPLOS.md).

## Sumário
1. [Visão geral](#1-visão-geral)
2. [Pré-requisitos](#2-pré-requisitos)
3. [Instalação](#3-instalação)
4. [Estrutura e configuração](#4-estrutura-e-configuração)
5. [Como invocar](#5-como-invocar)
6. [Referência de comandos](#6-referência-de-comandos)
7. [Skills de conhecimento e de revisão](#7-skills-de-conhecimento-e-de-revisão)
8. [Quality gate estático](#8-quality-gate-estático)
9. [Rotinas recomendadas](#9-rotinas-recomendadas)
10. [Pré-commit e CI](#10-pré-commit-e-ci)
11. [Compatibilidade](#11-compatibilidade)
12. [Solução de problemas](#12-solução-de-problemas)
13. [Limitações](#13-limitações)

---

## 1. Visão geral

```
 (uma vez)                        (a cada história)                          (sempre)
┌──────────────┐   ┌──────────────────┐   ┌─────────────────────────┐   ┌──────────────┐
│ Instalar     │   │ /projetar-testes │   │ /nova-feature  (mobile) │   │ Quality gate │
│ /mapear-     │ → │  regras, casos,  │ → │ /novo-teste-api · -web  │ → │ /revisar     │
│  projeto     │   │  prioridade      │   │  e -performance (carga) │   │ /corrigir    │
└──────────────┘   └──────────────────┘   └─────────────────────────┘   └──────────────┘
                                                                              │
              /revisar-cobertura (auditar lacunas)   ·   /documentar-features (relatório de casos)
```

**Princípio central:** o projeto é gerado por um scaffold da sua equipe. O kit **não impõe estrutura**: tudo que é específico do projeto fica em `.agents/project-profile.md` e `.agents/quality-gate.conf`, e eles **vencem** qualquer exemplo das skills.

**Onde ler o quê**

| Documento | Para quê |
|---|---|
| [GUIA-RAPIDO.md](GUIA-RAPIDO.md) | Recomendações e rotina do dia a dia, em uma página |
| Este README | Documentação de referência: instalação, estrutura, configuração, comandos, skills, quality gate |
| [docs/EXEMPLOS.md](docs/EXEMPLOS.md) | Passo a passo com o resultado esperado de cada comando |
| [docs/ESTRUTURA.md](docs/ESTRUTURA.md) | Estado atual do kit com árvores em imagem: estrutura, skills por tipo, mapa por frente e fluxo |
| [docs/INTEGRACAO-AGENTES.md](docs/INTEGRACAO-AGENTES.md) | Integração opcional com o agentes-qa-hub: da story no Jira ao teste automatizado com resultado no Zephyr |
| [exemplos/](exemplos/README.md) | Projeto bom e ruim para o quality gate + 5 projetos por stack com defeitos plantados e o [roteiro de teste](exemplos/ROTEIRO-DE-TESTE.md) das skills |
| [CONTRIBUTING.md](CONTRIBUTING.md) · [CHANGELOG.md](CHANGELOG.md) · [SECURITY.md](SECURITY.md) · [LICENSE](LICENSE) | Como contribuir, histórico de versões, segurança e licença (proprietária) |

## 2. Pré-requisitos

| Item | Para quê | Obrigatório |
|---|---|---|
| Antigravity **ou** Gemini CLI | Executar skills e comandos | Sim |
| Ruby (o mesmo do projeto mobile) | Relatório `/documentar-features`; RuboCop e Cucumber no gate | Sim |
| Bash (Git Bash ou WSL no Windows) | Rodar o `quality_gate.sh` | Sim, para o gate |
| Maven ou Gradle | Compilar o projeto Karate no gate | Se houver Karate |
| Node.js, Java ou Python (conforme o projeto) | Rodar os testes web, API e BDD das stacks opcionais; o kit não instala nada | Se houver |
| k6 ou JMeter | Executar os scripts de performance | Se houver |
| Node.js + `gherkin-lint` (`npm i -D gherkin-lint`) | Lint de Gherkin no gate | Opcional |
| `gitleaks` | Scanner de segredos dedicado, incluindo histórico git | Opcional |
| `npm` (com lockfile), `pip-audit`, `bundler-audit` | Auditoria de dependências no gate | Opcional (só roda o que estiver instalado) |

Nenhuma gem extra é necessária para o relatório: o script usa só a biblioteca padrão do Ruby. As checagens do gate para web, API alternativa e performance usam só `grep`: não exigem instalar as ferramentas dessas stacks.

## 3. Instalação

1. Copie `AGENTS.md`, `GEMINI.md`, a pasta `.agents/` **e a pasta `.gemini/`** para a **raiz** do repositório gerado pelo scaffold (onde ficam `Gemfile`, `features/` ou `pom.xml`). `README.md`, `GUIA-RAPIDO.md` e `docs/` são documentação do kit e não precisam ir.
2. Abra o repositório no Antigravity ou rode `gemini` na raiz.
3. Verifique o carregamento: no Gemini CLI, `/commands list` mostra os 10 comandos e `/skills list` as 27 skills (18 de conhecimento e revisão + 9 skills-comando; `documentar-features` conta nas 18 e também é um comando). No Antigravity, digitar `/` lista os comandos.
4. Rode `/mapear-projeto` e revise `.agents/project-profile.md` (campos `PREENCHER` são esperados até esse passo).

Nenhum arquivo do projeto é alterado pela instalação.

## 4. Estrutura e configuração

![Árvore geral do kit](docs/img/01-arvore-geral.png)

Versão em texto logo abaixo. Mais figuras (skills por tipo, mapa por frente e fluxo) em [docs/ESTRUTURA.md](docs/ESTRUTURA.md).

```
AGENTS.md                      # instruções do projeto para a IA (fonte única)
GEMINI.md                      # só importa o AGENTS.md (@AGENTS.md)
README.md                      # este arquivo
GUIA-RAPIDO.md                 # recomendações e rotina diária em uma página
docs/EXEMPLOS.md               # passo a passo com o resultado esperado de cada comando
docs/ESTRUTURA.md              # estado atual do kit: inventário, árvores em imagem e fluxo
docs/img/                      # imagens das árvores (+ fonte/ com os scripts que as geram)
exemplos/                      # projeto-bom/ruim (gate) + 5 projetos por stack e ROTEIRO-DE-TESTE.md
.github/                       # CI do kit, templates de issue e de PR
LICENSE · VERSION · CHANGELOG.md · CONTRIBUTING.md · SECURITY.md · .gitleaks.toml
.agents/
├── project-profile.md         # perfil do scaffold da sua equipe (fonte da verdade)
├── quality-gate.conf          # caminhos e regras do quality gate
├── skills/
│   ├── design-de-teste/       # técnicas de design de teste (+ references/tecnicas.md)
│   ├── documentar-features/   # relatório de casos (+ scripts/gerar_relatorio.rb, exemplo/)
│   ├── gherkin-bdd/           # padrão de escrita Gherkin
│   ├── appium-page-objects/   # padrão Ruby + Appium + Page Objects
│   ├── karate-api/            # padrão Karate
│   ├── web-e2e/               # Playwright/Cypress/Selenium (+ references/ por ferramenta)
│   ├── api-outras-stacks/     # REST Assured/Postman/pytest (+ references/)
│   ├── testes-de-performance/ # k6/JMeter (+ references/)
│   ├── bdd-outras-linguagens/ # Cucumber-JVM/JS, Behave, pytest-bdd (+ references/)
│   ├── static-quality-gate/   # checagens estáticas (+ scripts/quality_gate.sh)
│   ├── revisor-qa-geral/ revisor-gherkin/ revisor-appium-pom/ revisor-karate-api/
│   ├── revisor-web-e2e/ revisor-api-outras-stacks/ revisor-performance/ revisor-bdd-outras-linguagens/
│   └── mapear-projeto/ projetar-testes/ nova-feature/ novo-teste-api/ novo-teste-web/
│       novo-teste-performance/ revisar/ corrigir/ revisar-cobertura/    # skills-comando: cada uma é o /nome
.gemini/
└── commands/                  # 10 comandos .toml para o Gemini CLI (cada um injeta o perfil e a skill
                               # de mesmo nome — fonte única; /documentar-features é um deles)
```

### Os dois arquivos que adaptam o kit ao seu projeto
| Arquivo | O que guarda |
|---|---|
| `.agents/project-profile.md` | Caminhos, classe base das pages, formato de locators, métodos de espera, tags obrigatórias, regras da equipe, arquivos de referência, padrões de design de teste. Campos `PREENCHER` ainda não foram confirmados. |
| `.agents/quality-gate.conf` | Nasce **neutro** (nenhuma stack ativa). O `/mapear-projeto` o reescreve só com as stacks que o repositório tem (projeto Karate não fica com variável de Ruby) e o gate imprime `Stacks ativas: ...`. Regras gerais: tags proibidas, segredos, segurança, baseline. |

### Stacks opcionais (web, API alternativa, performance, BDD em outras linguagens)
O kit só trabalha com o que o repositório tem. O `/mapear-projeto` detecta as stacks e preenche as seções **8 a 11** do perfil (e as variáveis `WEB_*`, `API_ALT_*`, `PERF_*` do `.conf`); o que não existe fica `nenhum`, e as skills daquela stack **param** em vez de criar estrutura. Cada skill de conhecimento tem `references/` por ferramenta: o assistente lê só a da ferramenta do projeto.

| Stack | Skill de conhecimento | Revisor | Comando | Seção do perfil |
|---|---|---|---|---|
| Web E2E (Playwright, Cypress, Selenium) | `web-e2e` | `revisor-web-e2e` | `/novo-teste-web` | 8 |
| API: REST Assured, Postman/Newman, pytest + requests | `api-outras-stacks` | `revisor-api-outras-stacks` | `/novo-teste-api` (escolhe Karate ou a outra stack pelo perfil) | 9 |
| Performance (k6, JMeter) | `testes-de-performance` | `revisor-performance` | `/novo-teste-performance` | 10 |
| BDD em Java/JS/Python (Cucumber-JVM, Cucumber.js, Behave, pytest-bdd) | `bdd-outras-linguagens` | `revisor-bdd-outras-linguagens` | usado por `/novo-teste-web` e `/novo-teste-api` quando há Gherkin | 11 |

## 5. Como invocar

| Item | Antigravity | Gemini CLI |
|---|---|---|
| **Comando** (`/nome`) | Digite `/nome` no chat. Cada comando é uma **skill** de mesmo nome em `.agents/skills/<nome>/`; o Antigravity invoca skills por `/<nome-da-pasta>`. | Digite `/nome`: usa `.gemini/commands/<nome>.toml`, que injeta a skill de mesmo nome. Rode o `gemini` **na raiz do repositório**. Lista: `/commands list`; após editar, `/commands reload`. |
| **Skill de conhecimento ou revisão** | O agente a escolhe pela descrição; para garantir, cite o nome: *"use a skill `gherkin-bdd`"* (ou digite `/gherkin-bdd`). | **Não existe `/skill`.** O modelo ativa a skill sozinho pela descrição (com confirmação) ou quando você cita o nome: *"use a skill `gherkin-bdd`"*. Lista: `/skills list`; após editar, `/skills reload`. |
| **Instruções do projeto** | Lê `.agents/` do workspace. Se não ler o `AGENTS.md`, copie o conteúdo para `.agents/rules/`. | Lê `GEMINI.md`, que importa `AGENTS.md`. |
| **Scripts** | Terminal integrado | Terminal |

> **Importante (Gemini CLI):** no Gemini, `/nova-feature`, `/revisar` e os demais funcionam por **comandos `.toml`** (pasta `.gemini/commands/`); `/nome` não invoca skills. Se o Gemini responder "não existe essa skill", o comando não foi carregado: confira se `.gemini/commands/` está na **raiz do repositório** onde você abriu o `gemini` e rode `/commands reload`.
>
> **Importante (Antigravity):** os *workflows* (`.agents/workflows/`) estão sendo desativados pelo Google (a documentação de migração informa o fim em **19/10/2026**, com recomendação de migrar para skills). Por isso os comandos do kit são **skills**, não workflows, e continuam funcionando por `/nome`.

Os argumentos dos comandos são escritos em texto livre logo depois do comando, por exemplo `/projetar-testes <história e critérios de aceite>`.

## 6. Referência de comandos

Argumentos são texto livre depois do comando. Exemplos de uso e de saída: [docs/EXEMPLOS.md](docs/EXEMPLOS.md).

| Comando | Para quê | Argumento | Grava arquivos? |
|---|---|---|---|
| `/mapear-projeto` | Ler o código do scaffold e preencher o perfil e o `.conf`; reporta arquitetura, divergências, dívida legada e perguntas pendentes. Rode uma vez por repositório e quando a estrutura mudar | Pasta, em monorepo (`mobile/`) | Só `.agents/project-profile.md` e `.agents/quality-gate.conf` |
| `/projetar-testes` | Design de teste antes do código: regras, técnicas formais, casos priorizados, matriz de rastreabilidade e decisão da camada (API, mobile, web, performance ou manual) | História, critérios, trecho de documento ou Swagger | `docs/design-de-teste/<slug>.md` (local definido no perfil) |
| `/nova-feature` | Feature Gherkin mobile, Page Objects e steps, reaproveitando o que existe | Descrição do fluxo | Feature, pages e steps |
| `/novo-teste-api` | Teste de API na stack do projeto (Karate, REST Assured, Postman ou pytest), com schema e massa | Verbo, endpoint e casos | Teste, schema e massa |
| `/novo-teste-web` | Teste web E2E e Page Objects na ferramenta do projeto (Playwright, Cypress ou Selenium) | Jornada | Spec e pages |
| `/novo-teste-performance` | Script de carga (k6 ou JMeter) com thresholds, parametrização e massa. Não inventa SLO; não roda carga em produção sem autorização | Fluxo e requisito de carga | Script e massa |
| `/revisar` | Gate mais revisão completa por papel (Gherkin, Page Objects, Karate, Web, API, Performance, BDD) | Pasta ou arquivo; sem argumento, só os alterados no git | Não (só relatório) |
| `/corrigir` | Corrige os bloqueadores do gate e roda de novo, no máximo 3 vezes; não desliga regra, não edita configs, não gera baseline | Nenhum | Código com bloqueadores |
| `/revisar-cobertura` | Compara os testes existentes com um requisito ou design: lacunas, redundâncias, camada errada e testes fracos | Caminho do design ou texto da história | Não |
| `/documentar-features` | Relatório de casos de teste a partir de **todas** as features (mobile, Karate, web e API alternativa); opção de enriquecer Objetivo e Critérios sem inventar requisitos | `--tipo` (ex.: `web`) | `docs/relatorio-testes/` |

O relatório também roda direto: `ruby .agents/skills/documentar-features/scripts/gerar_relatorio.rb`. Ele é um arquivo **gerado**; a fonte da verdade é o `.feature`. Só lê Gherkin: testes que não são `.feature` ficam de fora.

## 7. Skills de conhecimento e de revisão

![As 27 skills por tipo](docs/img/02-skills-por-tipo.png)

Os comandos usam as skills; você também pode pedi-las diretamente.

| Skill | Tipo | Peça assim | Resultado |
|---|---|---|---|
| `design-de-teste` | Conhecimento | *"use a skill design-de-teste nesta história"* | Design de teste |
| `gherkin-bdd` | Conhecimento | *"reescreva este cenário no padrão gherkin-bdd"* | Cenário declarativo, com o checklist aplicado |
| `appium-page-objects` | Conhecimento | *"crie a page da tela X seguindo appium-page-objects"* | Page e steps no padrão do scaffold |
| `karate-api` | Conhecimento | *"crie a feature do endpoint Y com karate-api"* | Feature, schema e massa |
| `web-e2e` | Conhecimento | *"crie o teste da jornada X seguindo web-e2e"* | Spec e Page Objects na ferramenta do projeto |
| `api-outras-stacks` | Conhecimento | *"crie os testes do endpoint Y com api-outras-stacks"* | Testes REST Assured, Postman ou pytest, com contrato e massa |
| `testes-de-performance` | Conhecimento | *"modele e escreva o teste de carga de Z com testes-de-performance"* | Modelo de carga, script k6/JMeter com thresholds |
| `bdd-outras-linguagens` | Conhecimento | *"escreva os steps desta feature com bdd-outras-linguagens"* | Steps, hooks e contexto em Java, JS/TS ou Python |
| `static-quality-gate` | Conhecimento | *"rode o static-quality-gate"* | Resultado do gate (seção 8) |
| `documentar-features` | Conhecimento | *"gere o relatório de casos"* | Relatório de casos (seção 6) |
| `revisor-qa-geral` | Revisão | *"revisor-qa-geral nos arquivos alterados"* | Relatório de bloqueadores e melhorias |
| `revisor-gherkin` | Revisão | *"revisor-gherkin neste .feature"* | Cada achado com o trecho atual e a reescrita, nota de 0 a 10 por arquivo |
| `revisor-appium-pom` | Revisão | *"revisor-appium-pom nestes arquivos Ruby"* | Achados em pages, steps e support com código corrigido |
| `revisor-karate-api` | Revisão | *"revisor-karate-api nesta feature"* | Achados de contrato, auth, config e runner |
| `revisor-web-e2e` | Revisão | *"revisor-web-e2e nestes testes web"* | Achados em pages, specs e config web, com código corrigido |
| `revisor-api-outras-stacks` | Revisão | *"revisor-api-outras-stacks nesta coleção/teste"* | Achados de contrato, hardcode, timeout e CI |
| `revisor-performance` | Revisão | *"revisor-performance neste script k6/plano JMeter"* | Achados de modelagem, thresholds, parametrização e execução; perguntas em aberto |
| `revisor-bdd-outras-linguagens` | Revisão | *"revisor-bdd-outras-linguagens nestes steps"* | Achados em steps, hooks, contexto e dry-run |

As skills de revisão são **papéis**: elas diagnosticam e propõem; só alteram arquivos quando você pede.

## 8. Quality gate estático

**Para quê:** barrar falhas evitáveis antes de rodar no device ou na API. Não precisa de IA.

**Como fazer** (na raiz do repositório)
```bash
bash .agents/skills/static-quality-gate/scripts/quality_gate.sh
```
No Windows, use Git Bash ou WSL.

**O que é verificado**
| Mobile | API (Karate) |
|---|---|
| RuboCop do projeto | URL hardcoded em feature |
| `cucumber --dry-run --strict` (steps indefinidos, ambíguos, pendentes) | Segredos: varredura própria, abaixo |
| gherkin-lint (se houver `.gherkin-lintrc`) | `print` esquecido (aviso) |
| Tags proibidas (`@wip`, `@focus`) | Tags proibidas |
| `binding.pry`, `byebug`, `puts` de debug | Cenário sem `status`/`match` |
| `sleep` em pages e steps | Títulos de cenário duplicados |
| Driver (`find_element`, `$driver`) dentro de step | Compilação do projeto (Maven/Gradle) |
| `expect`/`assert` dentro de page | |
| Cenário sem `Então`; títulos duplicados | |
| Tag obrigatória ausente (se configurada) | |
| xpath em pages (aviso, ou bloqueio conforme o `.conf`) | |

**Segredos (todas as frentes):** o gate varre as raízes configuradas atrás de chave privada, chave AWS, token GitHub/Slack/Google, JWT, credencial em URL e `Bearer` (sempre bloqueiam), e de senha/segredo literal (aviso por padrão; `SECRETS_POLICY="block"` para bloquear). **O valor nunca é exibido** nem gravado na baseline; segredo que entrou na baseline precisa ser rotacionado. `SECRETS_SCAN="off"` desliga a seção se você já usa gitleaks.

**Segurança com ferramentas externas (opcional):** se estiverem instalados, o gate roda `gitleaks` (bloqueia por padrão, valores ocultados), `npm audit --audit-level=high` (exige `package-lock.json`), `pip-audit -r requirements*.txt` e `bundle-audit check --update`. Auditorias de dependência só **avisam** por padrão (`AUDIT_POLICY="block"` para bloquear). O que não estiver instalado é pulado e a saída informa; falha de rede da ferramenta vira aviso "não verificado". Variáveis no `.conf`: `SECURITY_TOOLS` (`auto`|`off`), `GITLEAKS_MODE`, `GITLEAKS_POLICY`, `GITLEAKS_ARGS`, `AUDIT_POLICY`. OWASP dependency-check para Maven/Gradle não está incluso: fica no CI.

**Papel do gate:** é um pré-check rápido e local, antes do gate oficial (SonarQube/CI, SAST, scanner de segredos e auditoria de dependências), que ele não substitui.

**Resultado esperado — aprovado**
```
== Resultado ==
✅ APROVADO — 0 bloqueadores, 2 aviso(s)
```
Código de saída `0`.

**Resultado esperado — reprovado**
```
  ❌ sleep em pages/steps
      screens/login_screen.rb:5:    sleep 2
  ❌ Cenários sem tag obrigatória /@JIRA-[0-9]+/ (mobile)
      features/specs/login/login.feature:12:   Cenário: Login sem card
== Resultado ==
❌ REPROVADO — 2 bloqueador(es), 1 aviso(s)
```
Código de saída `1`. Cada bloqueador aponta `arquivo:linha`. Avisos (`⚠️`) não reprovam.

**Projeto antigo com dívida legada — baseline**
```bash
bash .agents/skills/static-quality-gate/scripts/quality_gate.sh --baseline       # congela o que já existe
bash .agents/skills/static-quality-gate/scripts/quality_gate.sh                  # a partir daí, só problemas NOVOS reprovam
bash .agents/skills/static-quality-gate/scripts/quality_gate.sh --sem-baseline   # vê a dívida completa
```
Gera `.agents/quality-gate.baseline` (commite-o). A chave é regra + arquivo + conteúdo da linha, então mover linhas não ressuscita o legado; corrigir um item o remove da dívida, e o gate avisa sobre entradas obsoletas. O resultado mostra "N legado(s) ignorado(s) pela baseline". RuboCop usa o próprio `rubocop --auto-gen-config`; dry-run e gherkin-lint não entram na baseline.

**Ajustes:** edite `.agents/quality-gate.conf` (caminhos, `FORBIDDEN_TAGS`, `REQUIRED_TAG_REGEX`, `ALLOW_XPATH`, `EXTRA_RUBY_DIRS` para helpers globais, `PUTS_POLICY` = `warn`|`block` (padrão `warn`: `puts` em helpers é comum; `pry`/`byebug` sempre bloqueiam), `PAGE_ASSERTS`, `FILE_NAMING` = `snake_case`|`camelCase`|`PascalCase`|`any`, `BASELINE_FILE`). Se o scaffold não trouxer `.rubocop.yml` ou `.gherkin-lintrc`, há modelos em `.agents/skills/static-quality-gate/SKILL.md`.

## 9. Rotinas recomendadas

| Situação | Sequência |
|---|---|
| **História nova** | `/projetar-testes` → `/nova-feature`, `/novo-teste-api`, `/novo-teste-web` e/ou `/novo-teste-performance` → gate → `/revisar` |
| **Antes do PR** | Gate → `/revisar` → `/corrigir` (se reprovar) |
| **Auditar o que já existe** | `/revisar-cobertura` com a história ou o design |
| **Entregar documentação dos testes** | `/documentar-features` (com enriquecimento) |
| **Projeto novo ou estrutura mudou** | `/mapear-projeto` e revisar o perfil |
| **Com o agentes-qa-hub** (opcional) | `npm run atena -- avaliar` → `/projetar-testes` (lê o `story.json`) → `.feature` revisado → `npm run zeus -- --feature` → `/novo-teste-api` (tag e chave do `casos.json`) → gate → `/revisar`. Veja [docs/INTEGRACAO-AGENTES.md](docs/INTEGRACAO-AGENTES.md) |

## 10. Pré-commit e CI

O próprio kit tem CI (`.github/workflows/ci.yml`): valida o frontmatter das skills, as referências dos comandos, roda o gate nos `exemplos/` (bom = aprova, ruim = reprova) e o gitleaks.

No seu projeto, independem da IA:
```bash
# .git/hooks/pre-commit  (ou Lefthook/Overcommit)
#!/usr/bin/env bash
bash .agents/skills/static-quality-gate/scripts/quality_gate.sh
```
No CI, rode o mesmo script em um job **antes** dos jobs que sobem device farm ou Appium. Para publicar o relatório de casos, rode `ruby .agents/skills/documentar-features/scripts/gerar_relatorio.rb` e guarde o `.md` como artefato do pipeline.

## 11. Compatibilidade

- **Antigravity**: lê skills de `.agents/skills/` e as invoca por `/<nome-da-pasta>` (documentação de migração do Google). Regras ficam em `.agents/rules/`. O kit **não usa** `.agents/workflows/`, que o Google está descontinuando; se um dia o Google publicar o novo sistema de workflows, as skills-comando poderão ser migradas sem mudar o conteúdo.
- **Gemini CLI**: carrega o `GEMINI.md` (que importa o `AGENTS.md`). Alternativa: em `~/.gemini/settings.json`, `"context": { "fileName": ["AGENTS.md", "GEMINI.md"] }`. Skills de workspace são lidas de `.agents/skills/` (alias de `.gemini/skills/`, confirmado na documentação). Os `/comandos` vêm de `.gemini/commands/*.toml`: cada arquivo tem a descrição e um `prompt` com `{{args}}` (o texto digitado depois do comando) `@{.agents/project-profile.md}` (injeta o perfil do projeto) e `@{.agents/skills/<nome>/SKILL.md}` (injeta a skill). Para mudar o comportamento de um comando, edite **só** a skill.
- **Antigravity CLI**: segundo a documentação do Gemini CLI, desde 18/06/2026 o Antigravity CLI substitui o Gemini CLI para o plano gratuito e usuários Google One. Skills de workspace continuam em `.agents/skills/`; as globais ficam em `~/.gemini/antigravity-cli/skills/`.

## 12. Solução de problemas

| Sintoma | Causa provável | O que fazer |
|---|---|---|
| Gate: `bundle/Gemfile ausente — RuboCop e dry-run não executados` | `RUBY_ROOT` errado no `.conf` (o mobile só roda se `RUBY_ROOT` estiver preenchido) | Aponte `RUBY_ROOT` para a pasta do `Gemfile` ou rode `/mapear-projeto` |
| Gate: `Nenhuma pasta de features/pages encontrada` | Caminhos do `.conf` não batem com o scaffold | Ajuste `FEATURES_DIRS`, `PAGES_DIRS`, `STEPS_DIRS` |
| Gate trava ou falha no Windows | Rodando no PowerShell | Use Git Bash ou WSL |
| Gate reprova tudo em projeto antigo | Dívida legada | Corrija por área; o `/mapear-projeto` informa a contagem inicial |
| Relatório: `Nenhum arquivo .feature encontrado` | Caminhos do `.conf` | Confira `FEATURES_DIRS` e `KARATE_FEATURES_DIRS`; ou use `--raiz` |
| Relatório com menos casos do que o esperado | Cenários com `@ignore` | O resumo mostra quantos foram ignorados |
| IDs dos casos mudaram | IDs sequenciais (sem tag) | Coloque tag de ID no cenário (ex.: `@CT123`) e use `--id-tag` |
| Relatório: aviso de entrada obsoleta | Cenário renomeado ou removido | Atualize a chave em `enriquecimento.json` ou apague a entrada |
| `ERRO: ... não é um JSON válido` | `enriquecimento.json` com sintaxe quebrada | Corrija o JSON (aspas, vírgulas) |
| Antigravity: `/nome` não aparece | A pasta `.agents/skills/` não foi lida, ou o nome da pasta difere do `name` da skill | Abra o workspace na raiz do repositório; confira que a pasta da skill tem o mesmo nome do comando; reinicie a sessão |
| Antigravity: `/revisar` e outros sumiram de uma hora para outra | Eram workflows legados (`.agents/workflows/`), desativados em 19/10/2026 | Use esta versão do kit, em que os comandos são skills; apague `.agents/workflows/` se ainda existir |
| Gemini CLI: `/nova-feature` não é reconhecido ou responde "não existe essa skill" | Versão antiga do kit (só workflows `.md`); o Gemini precisa de comandos `.toml`, e `/nome` não aciona skills | Copie a pasta `.gemini/commands/` para a raiz do repositório, abra o `gemini` nessa raiz e rode `/commands reload`; confira com `/commands list` |
| Gemini CLI: skills do kit não aparecem em `/skills list` | `.agents/skills/` fora da raiz aberta, ou skill desativada | Abra o `gemini` na raiz do repositório, rode `/skills reload`; se necessário, `/skills enable <nome> --scope workspace` |
| Gemini CLI: o comando roda mas "não acha" a skill | O `gemini` foi aberto fora da raiz (o `@{...}` usa caminho relativo) | Abra o `gemini` na raiz do repositório |
| Gate acusa `PageObjectBridge`/helpers global sem herança | Scaffold usa helpers globais, não classe base | Informe a pasta em `EXTRA_RUBY_DIRS` e descreva o mecanismo no perfil (seção 2); o kit não exige `BasePage` |
| `/novo-teste-api` diz que não há Karate | Repositório só mobile (`KARATE_ROOT` vazio) | Esperado; o comando para sem criar estrutura |
| Features com `# language: en` e passos em português marcados como erro | Perfil sem a distinção palavra-chave x texto | Preencha as duas linhas da seção 3 do perfil |
| `/novo-teste-web`, `/novo-teste-performance` ou o revisor da stack diz que não há essa stack | Seção 8/10 do perfil `nenhum` ou raiz vazia no `.conf` | Esperado; se a stack existe, rode `/mapear-projeto` ou preencha a seção e a raiz (`WEB_ROOT`, `PERF_ROOT`...) |
| Gate não roda checagens de web/API/performance | `WEB_ROOT`, `API_ALT_ROOT` ou `PERF_ROOT` vazios no `.conf` | Preencha a raiz e as pastas (`*_DIRS`), relativas à raiz |
| Gate: `npm audit não executado: sem package-lock.json` | Auditoria exige lockfile | Commite o `package-lock.json` |
| Gate: `gitleaks encontrou segredos` | Segredo no código ou no histórico | Rotacione o segredo; para dívida antiga, `GITLEAKS_ARGS="--baseline-path ..."`; se o CI já cobre, `SECURITY_TOOLS="off"` |
| Gate acusa espera fixa, `.only` ou URL em teste web que é legítimo | As checagens são por texto (grep) | Corrija, ou registre na baseline com justificativa; não afrouxe as regras só para passar |
| A IA sugeriu caminho ou classe que não existe | Perfil com campos `PREENCHER` | Rode `/mapear-projeto` e preencha o perfil |

## 13. Limitações

- O script do relatório lê Gherkin em **português e inglês** e **não valida a sintaxe** (use o gate ou `cucumber --dry-run`).
- Em API, a tradução dos passos Karate é resumida (chamada, status e validações); passos complexos aparecem como código.
- O enriquecimento é ligado ao **título do cenário**: renomeá-lo exige atualizar a chave.
- O gate depende das ferramentas instaladas (Ruby/Bundler, Maven/Gradle, npx); o que não existir é informado como aviso e **não** é verificado.
- Gitleaks e auditorias só rodam se instalados e, no caso das auditorias, com rede para consultar a base de vulnerabilidades; senão ficam "não verificados". Eles não substituem SAST/SonarQube nem o OWASP dependency-check (Maven/Gradle) do CI.
- As checagens do gate para web, API alternativa e performance são por texto (grep): pegam o óbvio, geram falso positivo/negativo e não substituem linter nem revisão. ESLint, Checkstyle, Ruff e compilação dessas stacks ficam no CI do projeto.
- O `/documentar-features` lê as `.feature` das raízes mobile (`RUBY_ROOT`), Karate (`KARATE_ROOT`), web (`WEB_ROOT`) e API em outras stacks (`API_ALT_ROOT`). Testes **sem Gherkin** (specs Playwright/Cypress, pytest, REST Assured sem Cucumber, coleções Postman, k6/JMeter) **não entram** no relatório.
- Os exemplos de código das stacks novas ilustram princípios; confirme sintaxe e versão da ferramenta no projeto antes de copiar.
- As skills orientam e padronizam; a **qualidade final depende do perfil estar preenchido** e confirmado. Revise o que a IA gerar antes de commitar.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:60a43b9d57 -->
