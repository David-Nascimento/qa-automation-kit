---
name: static-quality-gate
description: Checagens estáticas que mantêm o projeto de automação sem falhas antes de rodar no device ou na API (RuboCop, cucumber dry-run, lint de Gherkin, varredura de padrões proibidos, compilação Karate). Use antes de commit, PR, ou ao final de qualquer alteração em features, pages, steps ou testes Karate.
---

> **Antes de usar esta skill, leia `.agents/project-profile.md`.** O projeto é gerado por um scaffold da empresa: caminhos, nomes de classes, formato de locators, métodos da classe base, tags e organização vêm do perfil. Os **princípios** desta skill valem sempre; os **exemplos de código e caminhos são ilustrativos** — traduza-os para a sintaxe e as convenções do scaffold. Em conflito, o perfil vence.


# Quality Gate estático

**Papel:** pré-check rápido e local, sem dependências obrigatórias, para barrar o óbvio antes do gate oficial (SonarQube/CI, SAST, scanner de segredos, auditoria de dependências). Ele não substitui esse gate: reduz o que chega até ele.

Rode tudo de uma vez:
```bash
bash .agents/skills/static-quality-gate/scripts/quality_gate.sh
```
O script retorna código ≠ 0 se houver bloqueador **novo**. **Os caminhos e as regras vêm de `.agents/quality-gate.conf`** — ajuste esse arquivo à estrutura do scaffold (ou rode `/mapear-projeto`). Rode sempre a partir da raiz do repositório (requer bash ≥ 4: Git Bash ou WSL no Windows).

| Comando | Efeito |
|---|---|
| `bash .../quality_gate.sh` | Verifica; se existir `quality-gate.baseline`, ignora a dívida legada e reprova só o que for novo |
| `bash .../quality_gate.sh --baseline` | **Congela a dívida atual** em `.agents/quality-gate.baseline` (commite o arquivo) |
| `bash .../quality_gate.sh --sem-baseline` | Ignora a baseline e mostra tudo |

## O que é verificado

| # | Checagem | Ferramenta | Bloqueia? |
|---|---|---|---|
| 1 | Estilo e erros Ruby | `bundle exec rubocop` | Sim |
| 2 | Steps indefinidos/ambíguos/pendentes | `bundle exec cucumber --dry-run --strict` | Sim |
| 3 | Lint de Gherkin (mobile) | `gherkin-lint` (npm) ou checagem embutida | Sim |
| 4 | Tags proibidas (`@wip`, `@focus`) | grep | Sim |
| 5a | `binding.pry`, `byebug`, `debugger` em pages, steps, support e `EXTRA_RUBY_DIRS` | grep | Sim |
| 5b | `puts`/`pp` nas mesmas pastas (pode ser log legítimo) | grep | Conforme `PUTS_POLICY` (padrão: aviso) |
| 6 | `sleep` em pages/steps | grep | Sim |
| 7 | `find_element`/`$driver` dentro de step definitions | grep | Sim |
| 8 | `expect`/`assert` dentro de Page Objects | grep | Conforme `PAGE_ASSERTS` (padrão: sim) |
| 9 | Cenário sem `Então` | checagem embutida | Sim |
| 10 | Títulos de cenário duplicados | checagem embutida | Sim |
| 11 | Karate: URL `http(s)://` hardcoded em `.feature` | grep | Sim |
| 12 | Karate: `print` esquecido | grep | Aviso |
| 13 | Karate compila (sem executar) | `mvn -q test-compile` | Sim |
| 14 | xpath em pages | grep | Conforme `ALLOW_XPATH` (padrão: aviso) |
| 15 | Nome de arquivo `.rb` fora da convenção (`FILE_NAMING`) em pages e steps | find | Sim, se configurado |

## Stacks opcionais (só rodam se a raiz estiver no `.conf`)
| Stack (raiz no `.conf`) | Checagens (todas respeitam a baseline) |
|---|---|
| Web (`WEB_ROOT`) | espera fixa (`waitForTimeout`, `cy.wait(ms)`, `Thread.sleep`, `time.sleep`) · `.only`/`fit` · `debugger`/`page.pause()`/`cy.debug()` · URL hardcoded em `goto`/`visit`/`get` · `expect`/`assert` em pages (`PAGE_ASSERTS`) · xpath (`ALLOW_XPATH`) · `console.log` (`PUTS_POLICY`) · tags proibidas, cenário sem `Então` e títulos duplicados em `.feature` web |
| API outras stacks (`API_ALT_ROOT`) | URL hardcoded em código e em coleção Postman (`"raw"`) · `sleep` (aviso) · `requests` sem `timeout` (aviso) |
| Performance (`PERF_ROOT`) | k6: URL hardcoded, sem `thresholds`, `console.log` (aviso) · JMeter: host literal, plano sem assertion, listener gráfico habilitado (aviso) |

As checagens das stacks novas usam grep: são um filtro barato, não substituem a revisão (`revisor-*`). Lint e compilação dessas stacks (ESLint, Checkstyle, Ruff, `mvn test-compile`) ficam no CI do projeto; o gate não os invoca.

## Segredos (todas as frentes)
Seção própria do gate: varre as raízes configuradas (`RUBY_ROOT`, `KARATE_ROOT`, `WEB_ROOT`, `API_ALT_ROOT`, `PERF_ROOT`, sem repetir pastas) em `.rb`, `.feature`, `.js/.ts`, `.java/.kt`, `.py`, `.json`, `.yml/.yaml`, `.jmx`, `.properties`, `.env*` e `.sh`. Ignora `node_modules`, `.git`, `.agents` e lockfiles.

| Regra | Padrão | Nível |
|---|---|---|
| Segredo de alta confiança | chave privada (`BEGIN ... PRIVATE KEY`), chave AWS (`AKIA`/`ASIA`), token GitHub (`ghp_...`), Slack (`xox...`), chave Google (`AIza...`), JWT, credencial em URL (`usuario:senha@host`) | **sempre bloqueia** |
| Bearer token hardcoded | `Bearer` + 20 ou mais caracteres | **sempre bloqueia** |
| Senha/segredo literal | `password`, `senha`, `secret`, `api_key`, `client_secret` etc. recebendo um texto literal (ignora placeholders como `<SENHA>`, `${VAR}`, `changeme`, `exemplo`) | `SECRETS_POLICY`: `warn` (padrão) \| `block` \| `allow` |

- **O valor encontrado nunca é impresso** (nem no terminal, nem no log do CI, nem na baseline): a saída traz `arquivo:linha` e uma referência (hash) da linha.
- **Segredo na baseline é segredo vazado**: o que já foi commitado precisa ser **rotacionado**; a baseline só evita que o gate trave o time enquanto isso.
- `SECRETS_SCAN="off"` desliga a seção quando um scanner dedicado (gitleaks etc.) já cobre o repositório.
- É um **pré-check**: padrões conhecidos, sem varrer o histórico do git. Não substitui gitleaks, SonarQube, SAST ou auditoria de dependências no CI. Para ir além, a seção seguinte usa ferramentas dedicadas quando instaladas.

## Segurança com ferramentas externas (opcional)
Seção "Segurança (ferramentas externas)": roda **somente o que estiver instalado**; o que faltar é pulado e a saída diz isso (nunca finge ter verificado). `SECURITY_TOOLS="off"` desliga a seção quando o CI já cobre.

| Ferramenta | Quando roda | Nível |
|---|---|---|
| `gitleaks detect --redact` | Instalado. `GITLEAKS_MODE`: `auto` (histórico git se houver `.git`, senão só arquivos), `git` ou `dir` | `GITLEAKS_POLICY` (padrão `block`) |
| `npm audit --audit-level=high` | Raiz com `package.json` **e** lockfile (sem lockfile: aviso) | `AUDIT_POLICY` (padrão `warn`) |
| `pip-audit -r requirements*.txt` | Instalado e há `requirements*.txt` na raiz | `AUDIT_POLICY` |
| `bundle-audit check --update` | Instalado e há `Gemfile.lock` | `AUDIT_POLICY` |

- Falha da própria ferramenta (rede, registro, código inesperado) vira **aviso "não verificado"**, não reprovação.
- Gitleaks: o valor do segredo sai ocultado (`--redact`). Para dívida antiga use `GITLEAKS_ARGS="--baseline-path ..."` (a baseline do gate não se aplica a ele).
- Não cobertos aqui (ficam no CI): OWASP dependency-check para Maven/Gradle, SAST e SonarQube.

## Dívida legada: a baseline
Em projeto que já existe, o gate reprova coisas antigas e ninguém consegue usá-lo. Solução:
1. `bash .agents/skills/static-quality-gate/scripts/quality_gate.sh --baseline` registra os bloqueadores atuais (regra + arquivo + conteúdo da linha, **sem número de linha**, então editar o arquivo acima não invalida o registro).
2. Commite `.agents/quality-gate.baseline`. Dali em diante o gate reprova **só o que for novo**.
3. Quando alguém corrige dívida antiga, o gate avisa ("N ocorrência(s) da baseline já foram corrigidas"): rode `--baseline` de novo para encolher o arquivo.
4. O que **não** entra na baseline: RuboCop (use `rubocop --auto-gen-config`, que gera o `.rubocop_todo.yml`), `cucumber --dry-run`, gherkin-lint e compilação. Esses reprovam sempre que falharem.

## Configuração recomendada

### `.rubocop.yml` (só se o scaffold não trouxer um — se trouxer, use o dele)
```yaml
require:
  - rubocop-rspec
AllCops:
  TargetRubyVersion: 3.2
  NewCops: enable
  Exclude: ['vendor/**/*']
Style/Documentation:
  Enabled: false
Metrics/MethodLength:
  Max: 15
Metrics/BlockLength:
  Exclude: ['features/step_definitions/**/*']
Lint/Debugger:
  Enabled: true
Style/GlobalVars:
  AllowedVariables: ['$driver']
```

### `.gherkin-lintrc` (mobile)
```json
{
  "no-files-without-scenarios": "on",
  "no-unnamed-features": "on",
  "no-unnamed-scenarios": "on",
  "no-dupe-scenario-names": ["on", "anywhere"],
  "no-dupe-feature-names": "on",
  "no-empty-file": "on",
  "no-trailing-spaces": "on",
  "no-multiple-empty-lines": "on",
  "no-restricted-tags": ["on", { "tags": ["@wip", "@focus"] }],
  "no-scenario-outlines-without-examples": "on",
  "one-space-between-tags": "on",
  "use-and": "on",
  "indentation": ["on", { "Feature": 0, "Background": 2, "Scenario": 2, "Step": 4, "Examples": 4, "example": 6 }],
  "max-scenarios-per-file": ["on", { "maxScenarios": 15 }],
  "name-length": ["on", { "Feature": 80, "Scenario": 100, "Step": 100 }]
}
```
Instalação: `npm i -D gherkin-lint`.

## Integração recomendada
- **Git hook** (`.git/hooks/pre-commit` ou Lefthook/Overcommit): chama o script.
- **CI**: um job `quality-gate` antes dos jobs que sobem device farm/Appium.

## Ao falhar
1. Leia a seção marcada `❌` na saída.
2. Corrija a causa (não desabilite o cop/regra sem justificativa no PR).
3. Rode o gate de novo até ficar `✅`.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:f091a52fda -->
