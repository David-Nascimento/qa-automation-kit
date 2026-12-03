---
name: bdd-outras-linguagens
description: Padrão de step definitions, hooks e organização para BDD fora de Ruby - Cucumber-JVM (Java/Kotlin), Cucumber.js (JavaScript/TypeScript), Behave e pytest-bdd (Python). Use ao criar ou revisar steps, hooks, runners e contexto compartilhado nessas stacks, para web, API ou mobile.
---

> **Antes de usar esta skill, leia `.agents/project-profile.md`** (seção 11 — BDD em outras linguagens). Linguagem, runner, pastas e convenções vêm de lá e **vencem** os exemplos. Para o texto das `.feature`, use a skill `gherkin-bdd` (vale para qualquer linguagem). Para Ruby + Cucumber, use `appium-page-objects`.

> **Guarda:** se a seção 11 do perfil estiver `nenhum`/vazia, não há BDD fora de Ruby: informe e **pare**.

# BDD em Java, JavaScript/TypeScript e Python

Detalhes por stack em `references/` (leia só a do projeto): `references/cucumber-jvm.md` · `references/cucumber-js.md` · `references/behave-pytest-bdd.md`.

## 1. Princípios (os mesmos do Ruby, traduzidos)
1. **Steps finos**: o step só orquestra Page Objects/clients/helpers. Sem lógica de negócio, sem acesso direto a driver, HTTP ou banco dentro do step.
2. **Reuso de steps**: antes de criar, procure frase equivalente nos steps existentes (`grep` nas pastas do perfil). Sem sinônimos duplicados.
3. **Expressões claras**: use Cucumber Expressions (`{string}`, `{int}`) em vez de regex quando possível (Cucumber-JVM/JS); no Behave/pytest-bdd use os *parsers* da biblioteca. Evite regex que gere ambiguidade.
4. **Estado compartilhado explícito e isolado por cenário**: injete um objeto de contexto por cenário (PicoContainer/DI no Cucumber-JVM, `World` no Cucumber.js, `context` no Behave, fixtures no pytest-bdd). Nada de variável estática/global entre cenários.
5. **Hooks só para ciclo de vida**: abrir/fechar driver, limpar massa, anexar evidência na falha. Sem regra de negócio em hook.
6. **Asserts nos steps `Então`**, com a biblioteca do projeto (AssertJ/JUnit, chai/expect, `assert`/pytest) e mensagem quando não óbvia. Page Objects e clients não afirmam (salvo padrão do scaffold).
7. **Zero espera fixa e zero debug esquecido** (`Thread.sleep`, `setTimeout` de espera, `time.sleep`, `System.out.println`/`console.log`/`print` de depuração).
8. **Tags**: execução e foco conforme o perfil; `@wip`/`@focus` proibidas na branch principal.
9. **Dry-run no gate**: o projeto deve conseguir listar steps indefinidos/ambíguos sem executar (ver cada referência).
10. **Idioma**: palavras-chave (`# language:`) e texto dos passos conforme o perfil (mesma regra da skill `gherkin-bdd`, seção 1b).

## 2. Mapa rápido entre stacks
| Conceito | Cucumber-JVM | Cucumber.js | Behave | pytest-bdd |
|---|---|---|---|---|
| Step | `@Given/@When/@Then` | `Given/When/Then` | `@given/@when/@then` | `@given/@when/@then` |
| Contexto do cenário | DI (PicoContainer) | `World` | `context` | fixtures |
| Hooks | `@Before/@After` | `Before/After` | `environment.py` | fixtures/hooks do pytest |
| Dry-run | `cucumber.execution.dry-run=true` | `--dry-run` | `--dry-run` | `pytest --collect-only` (detecta step ausente ao coletar) |
| Tags | `cucumber.filter.tags` | `--tags` | `--tags`/`-t` | `-m`/marcadores |

## 3. Checklist rápido
- [ ] Linguagem, runner e pastas conforme o perfil (seção 11); mesmo estilo dos steps existentes.
- [ ] Step com poucas linhas, só orquestrando; sem driver/HTTP direto.
- [ ] Sem estado estático/global; contexto por cenário.
- [ ] Hooks só de ciclo de vida; evidência na falha.
- [ ] Sem espera fixa, sem debug, sem `@wip`/`@focus`.
- [ ] Dry-run limpo (sem steps indefinidos/ambíguos).

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:87f0319cf6 -->
