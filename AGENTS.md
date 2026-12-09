# Projeto de Automação de Testes — Instruções para o assistente de IA

Este repositório foi **gerado pelo scaffold da sua equipe**. A arquitetura dele é fixa e é a referência — não a reestruture.
(Lido por Gemini CLI via `GEMINI.md` e pelo Antigravity como instrução do projeto.)

## Leitura obrigatória antes de qualquer tarefa
1. **`.agents/project-profile.md`** — caminhos, nomes, classes base, convenções e regras da equipe. **É a fonte da verdade.**
2. A skill da área em que vai trabalhar (`gherkin-bdd`, `appium-page-objects`, `karate-api`, `web-e2e`, `api-outras-stacks`, `testes-de-performance`, `bdd-outras-linguagens`) e, dentro dela, só a `references/` da ferramenta do projeto.
3. Os arquivos listados em "Exemplos de referência" no perfil: imite-os.

Se a seção do perfil da stack (8 a 11) estiver `nenhum`/vazia, a stack **não existe** neste repositório: informe e pare; não crie estrutura nova sem pedido.
Se o perfil ainda tiver campos `PREENCHER` relevantes para a tarefa, execute o comando `/mapear-projeto` ou pergunte ao usuário. **Nunca invente caminho, nome de classe ou método.**

## Hierarquia de decisão
1. Regras da equipe e convenções do scaffold (perfil do projeto)
2. Código existente no repositório (o que já está em uso)
3. Princípios das skills (Gherkin declarativo, steps finos, sem `sleep`, etc.)
4. Exemplos de código das skills — **apenas ilustrativos**, adapte à sintaxe do scaffold

Se um princípio das skills conflitar com o scaffold, siga o scaffold e aponte o conflito como *sugestão*, nunca como bloqueador.

## Stack (o que existe de fato é definido pelo perfil)
- Mobile: Ruby + Cucumber + Appium, arquitetura Page Objects
- API: Karate Framework
- Web E2E: Playwright, Cypress ou Selenium (TS/JS, Java ou Python), com Page Objects
- API em outras stacks: REST Assured, Postman/Newman, pytest + requests
- Performance: k6 ou JMeter
- BDD em outras linguagens: Cucumber-JVM, Cucumber.js, Behave, pytest-bdd

Use **só** as stacks que o repositório tem (seções 2, 4 e 8 a 11 do perfil). O que não existe, não se cria.

**Depois do `/mapear-projeto`, tudo parte da estrutura mapeada:** o perfil e o `.agents/quality-gate.conf` descrevem só as stacks reais; seção `nenhum` = não aplicar, não sugerir e não criar nada dessa stack (nem regras, nem exemplos, nem variáveis de configuração). Ao receber um comando (`/nome` no Gemini/Antigravity ou `@nome` no Codex), carregue a skill de mesmo nome por inteiro e execute todos os passos até o formato de resposta final.

## Princípios (valem dentro de qualquer estrutura)
0. **Projete antes de escrever**: toda história nova passa pela skill `design-de-teste` (regras → técnicas → casos → nível de automação).
1. **Gherkin declarativo**: comportamento de negócio, sem cliques, ids ou detalhes técnicos.
2. **Steps finos**: step definition só orquestra pages/helpers; nada de driver direto em step.
3. **Pages sem asserts** (salvo se o scaffold definir outro padrão — ver perfil).
4. **Zero `sleep`**: use as esperas da classe base do scaffold.
5. **Karate sem hardcode**: URL, tokens e credenciais vêm da config/ambiente do scaffold.
6. **Todo teste de API (Karate ou outra stack) valida status e corpo** (schema quando o projeto usa schemas).
7. **Nada na branch principal com** tags proibidas, `binding.pry`, `byebug`, `puts`/`print` de debug, nem equivalentes de outras stacks (`.only`, `debugger`, `page.pause()`, `console.log` de debug).
8. Antes de concluir, rode o quality gate (skill `static-quality-gate`).
9. **Web E2E**: Page Objects, locators estáveis (papel/rótulo/atributo de teste), sem espera fixa, sem URL ou credencial hardcoded; regra de negócio vai para API, não para a UI.
10. **API em qualquer stack**: sem hardcode de URL/token/senha, timeout explícito, massa própria e testes independentes.
11. **Performance**: todo script tem critério de aprovação automático (thresholds/assertions) e é parametrizado; **nunca invente SLO ou volume** (pergunte ou marque `ASSUMIDO`) e nunca rode carga em produção sem autorização explícita.

## Integração opcional com o agentes-qa-hub
Se a seção 12 do perfil estiver preenchida, os agentes (Jira, Zephyr, Jenkins) e o kit trabalham juntos por arquivos em `<pasta dos agentes>/saida/<STORY>/`: `story.json` (critérios avaliados) alimenta o `/projetar-testes`; `casos.json` (chave e tag de cada caso no Zephyr) vai para os testes criados por `/novo-teste-api`, `/novo-teste-web` e `/nova-feature`. O kit **só lê** esses arquivos e nunca chama Jira ou Jenkins. Guia: `.agents/integracao-agentes.md`.

## Conduta
- Responda em português.
- Não faça commit nem push, e não gere ou atualize a baseline do gate (`--baseline`), sem pedido explícito.
- Se uma ferramenta do gate não estiver instalada (Ruby/Bundler, Maven/Gradle, npx), diga o que deixou de ser verificado; não declare "aprovado" como se tudo tivesse rodado.

## Skills de conhecimento
`design-de-teste` · `documentar-features` · `gherkin-bdd` · `appium-page-objects` · `karate-api` · `static-quality-gate` · `web-e2e` · `api-outras-stacks` · `testes-de-performance` · `bdd-outras-linguagens`

## Skills de revisão (papéis)
| Skill | Quando usar |
|---|---|
| `revisor-qa-geral` | Revisão completa antes de commit/PR; roda o gate e aplica as demais |
| `revisor-gherkin` | Revisar ou escrever `.feature` |
| `revisor-appium-pom` | Revisar ou criar pages, steps e support em Ruby |
| `revisor-karate-api` | Revisar ou criar features Karate, schemas e config |
| `revisor-web-e2e` | Revisar ou criar testes web (Playwright, Cypress, Selenium) e Page Objects |
| `revisor-api-outras-stacks` | Revisar ou criar testes de API em REST Assured, Postman/Newman ou pytest + requests |
| `revisor-performance` | Revisar ou criar scripts de performance (k6, JMeter) |
| `revisor-bdd-outras-linguagens` | Revisar ou criar steps/hooks em Cucumber-JVM, Cucumber.js, Behave ou pytest-bdd |

## Comandos (`/`)
`/mapear-projeto` · `/projetar-testes` · `/revisar-cobertura` · `/documentar-features` · `/nova-feature` · `/novo-teste-api` · `/novo-teste-web` · `/novo-teste-performance` · `/revisar` · `/corrigir`

Cada comando é uma **skill de mesmo nome** em `.agents/skills/<nome>/SKILL.md` (fonte única). No Antigravity, `/nome` invoca a skill diretamente. No Gemini CLI, `/nome` é um comando `.gemini/commands/<nome>.toml` que injeta esse mesmo arquivo; as demais skills (conhecimento e revisão) são ativadas pelo nome ou pela descrição, sem `/`.

## Fluxo recomendado para uma história nova
1. `/projetar-testes` → documento de design (regras, casos, prioridade, nível de automação)
2. `/nova-feature` (mobile), `/novo-teste-api` (Karate ou outra stack de API), `/novo-teste-web` e `/novo-teste-performance` a partir da seção "Cenários a automatizar"
3. `/revisar` antes do PR · `/revisar-cobertura` para auditar o que já existe · `/documentar-features` para gerar o relatório de casos a partir de todas as features

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:81f889c68e -->
