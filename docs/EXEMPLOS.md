# Exemplos: passo a passo com o resultado esperado

Complemento do [README](../README.md) (referência) e do [GUIA-RAPIDO](../GUIA-RAPIDO.md) (rotina diária). Mostra, comando a comando, como invocar e o que esperar como saída.

> As referências a "Passo N" em outros arquivos apontam para este documento.

### Passo 0 — Instalar o kit no repositório

**Como fazer**
1. Copie `AGENTS.md`, `GEMINI.md`, a pasta `.agents/` **e a pasta `.gemini/`** para a **raiz** do repositório gerado pelo scaffold (a pasta onde ficam `Gemfile`, `features/` ou `pom.xml`).
2. Abra o repositório no Antigravity ou rode `gemini` na raiz do repositório.
3. Confirme o carregamento (Gemini CLI): `/commands list` deve listar os 10 comandos e `/skills list` as 27 skills (18 de conhecimento e revisão + 9 skills-comando).

**Resultado esperado**
- Na raiz do repositório existem `AGENTS.md`, `GEMINI.md` e `.agents/`.
- Nenhum arquivo do projeto foi alterado.
- No Gemini CLI, `/commands list` mostra `/mapear-projeto`, `/projetar-testes`, `/nova-feature`, `/novo-teste-api`, `/novo-teste-web`, `/novo-teste-performance`, `/revisar`, `/corrigir`, `/revisar-cobertura` e `/documentar-features`; `/skills list` mostra as 27 skills do kit (18 de conhecimento e revisão + 9 skills-comando; `documentar-features` conta nas 18 e também é um comando).
- No Antigravity, ao digitar `/`, aparecem os comandos do kit (`/nova-feature`, `/revisar`...), e o assistente, ao ser perguntado "quais skills existem?", lista as 27 skills.

---

### Passo 1 — `/mapear-projeto`

**Para quê:** ensinar o kit a arquitetura **real** do seu projeto, lendo o código gerado pelo scaffold. Rode **uma vez por repositório** e de novo quando a estrutura mudar.

**Como fazer**
```
/mapear-projeto
```
Em monorepo, informe a pasta: `/mapear-projeto mobile/`.

**O que acontece:** o assistente lista a árvore, localiza `Gemfile`, `env.rb`, `hooks.rb`, classe base das pages, `pom.xml`/`build.gradle`, `karate-config.js` e runners; lê alguns arquivos de referência; preenche o perfil e o `.conf`; roda o gate e conta as falhas que já existem.

**Resultado esperado**
- `.agents/project-profile.md` preenchido com valores reais (cada um com o arquivo de onde veio), `Status: rascunho`. O que não foi possível descobrir fica `PREENCHER`.
- `.agents/quality-gate.conf` com os caminhos e convenções reais (`RUBY_ROOT`, `FEATURES_DIRS`, `PAGES_DIRS`, `STEPS_DIRS`, `EXTRA_RUBY_DIRS`, `FILE_NAMING`, `PUTS_POLICY`; `KARATE_ROOT` vazio se o repositório não tem Karate).
- Nenhum arquivo fora de `.agents/` alterado.
- Uma resposta em formato fixo: **Arquitetura** (pastas, mecanismo das pages — herança ou helpers globais —, palavras-chave do Gherkin x idioma dos passos, estilo de nomes), **Divergências** (tabela item | skill assume | projeto real | ação), **Dívida legada** (nº por regra, com sugestão de `--baseline`) e **Perguntas pendentes**.

**Depois disso (você):** responda às perguntas editando o perfil (principalmente seções 3 e 5: tags obrigatórias e regras da empresa) e troque `Status` para `confirmado`.

---

### Passo 2 — Quality gate estático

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

---

### Passo 3 — `/projetar-testes`

**Para quê:** projetar os testes **antes** de escrever Gherkin: extrair regras, aplicar técnicas formais (partição de equivalência, valor limite, tabela de decisão, transição de estado, pairwise), priorizar por risco e decidir o nível de automação (API, mobile ou manual).

**Como fazer**
```
/projetar-testes
História: Como cliente quero transferir via Pix para pagar contas.
Critérios: limite diário de R$ 1.000,00; transferência só com saldo suficiente; ...
```
Cole a história, os critérios de aceite, um trecho de documento ou o contrato/Swagger.

**O que acontece:** o assistente extrai as regras (`R1`, `R2`...), lista as ambiguidades como perguntas (se uma bloquear um caso P1, ele para e pergunta), aplica as técnicas e os checklists de mobile/API e salva o documento.

**Resultado esperado**
- Arquivo `docs/design-de-teste/<slug>.md` (ou o local do perfil, seção 7) com:
  1. Regras de negócio numeradas
  2. Ambiguidades e premissas (`ASSUMIDO` quando seguiu sem resposta)
  3. Técnicas aplicadas
  4. **Tabela de casos**: ID, regra, técnica, condição/dados, resultado esperado, prioridade (P1/P2/P3), nível (API/Mobile/Manual), automatizar (Sim/Não)
  5. Rastreabilidade (toda regra tem ao menos um caso)
  6. Fora de escopo e riscos
  7. **Cenários a automatizar**, com títulos já no padrão Gherkin
- Resposta com: nº de regras, nº de casos por nível, nº de perguntas abertas.
- **Nenhum `.feature` escrito** neste passo. O assistente pergunta se deve seguir para o passo 4.

---

### Passo 4 — `/nova-feature` e `/novo-teste-api`

**Para quê:** escrever os testes a partir do design, reaproveitando steps e schemas existentes.

**Como fazer**
```
/nova-feature Cliente transfere via Pix com saldo insuficiente
/novo-teste-api POST /pix/transferencias — valor no limite retorna 201, acima do limite retorna 422
```
Se existir design de teste, o assistente parte dos casos marcados `Mobile` ou `API` com `Automatizar = Sim`. Sem design, ele sugere rodar o Passo 3 antes.

**Resultado esperado — `/nova-feature` (mobile)**
- Arquivo `.feature` na pasta de features do perfil, com idioma, narrativa, ator, tags e ID de caso conforme o perfil; um `Quando` por cenário; `Então` verificável; títulos descritivos e únicos.
- **Lista de passos novos** que ainda não têm step definition.
- Ao final roda o quality gate; enquanto os steps novos não existirem, o `cucumber --dry-run` acusa "indefinidos" (esperado).
- Pergunta se deve gerar steps e page (usa a skill `revisor-appium-pom`, com a classe base, os locators e as esperas **do scaffold**; locators não confirmados ficam marcados `# TODO: confirmar locator no Appium Inspector`).

**Resultado esperado — `/novo-teste-api` (Karate ou outra stack de API)**
- O comando lê as seções 4 e 9 do perfil e usa a stack que o projeto tem (Karate, REST Assured, Postman/Newman ou pytest + requests); sem nenhuma das duas, ele para.
- Feature com caminho feliz e negativos aplicáveis (400/401/404/409/422), cada cenário com `status` e validação do corpo.
- Schema e massa de dados nas pastas e nos padrões do perfil; sem URL ou token fixos.
- O quality gate é executado ao final e o resultado é informado.

**Resultado esperado — `/novo-teste-web`**
- Spec e Page Objects na ferramenta, linguagem e convenções da seção 8 do perfil (Playwright, Cypress ou Selenium); locators estáveis, sem espera fixa, asserts no teste, URL e credenciais por configuração. Locators não confirmados ficam marcados com `TODO`.
- Se o projeto usa Gherkin no web, a `.feature` segue a skill `gherkin-bdd` e os steps seguem `bdd-outras-linguagens`.
- O quality gate é executado ao final e o resultado é informado.

**Resultado esperado — `/novo-teste-performance`**
- Antes do script, o assistente levanta objetivo, perfil de carga, SLOs, ambiente e massa. **Não inventa metas**: o que faltar vira pergunta ou `ASSUMIDO`.
- Script k6 ou plano JMeter com fases (ramp-up, patamar, ramp-down), think time, checks/assertions, **thresholds** como critério de aprovação e tudo parametrizado (`__ENV`, `-J`).
- Comando de execução sem GUI, massa necessária e destino do resultado; o gate roda ao final.

---

### Passo 5 — `/revisar`

**Para quê:** revisão completa antes de commit ou PR (Gherkin, Page Objects, Karate), somando o gate às revisões especializadas.

**Como fazer**
```
/revisar
/revisar mobile/features/login
```
Sem argumento, revisa só os arquivos alterados no git.

**Resultado esperado**
```
## Resultado do Quality Gate: ❌ REPROVADO

### Bloqueadores (impedem merge)
- [features/login/login.feature:14] passo imperativo com detalhe de UI → "Quando ele faz login com credenciais válidas"

### Melhorias recomendadas
- [pages/login_page.rb:22] método expressa mecânica (clicar_botao_2) → renomear para a intenção

### Resumo
- Arquivos analisados: 6 (features: 2, ruby: 3, karate: 1)
- Bloqueadores: 1 | Melhorias: 1
```
- Cada item traz arquivo, linha e a correção concreta.
- **Nenhum arquivo é alterado.** Diferença de estilo em relação aos exemplos das skills nunca é bloqueador: bloqueia o que quebra execução, viola regra da empresa (perfil) ou está na lista de critérios de bloqueador do `revisor-qa-geral` (sleep, debug esquecido, tags proibidas, Karate sem `status`/validação do corpo etc.). Princípio das skills que conflite com o scaffold vira sugestão.

---

### Passo 6 — `/corrigir`

**Para quê:** corrigir os bloqueadores do gate e repetir até passar.

**Como fazer**
```
/corrigir
```

**Resultado esperado**
- Os bloqueadores são corrigidos seguindo as skills e o perfil; **nenhuma regra do RuboCop ou do gherkin-lint é desligada** para passar.
- O gate roda de novo até `✅ APROVADO`, no máximo **3 vezes**; se sobrar bloqueador, o assistente para e explica quais e por quê.
- Ele **não** edita `.rubocop*.yml`, `.gherkin-lintrc` nem `quality-gate.conf`, e **não** roda `--baseline` para fazer o gate passar.
- Resposta com o resumo do que mudou (diff resumido).
- Se a correção exigir decisão de negócio (por exemplo, qual é o resultado esperado de um cenário sem `Então`), o assistente **para e pergunta**.

---

### Passo 7 — `/revisar-cobertura`

**Para quê:** comparar os testes existentes com um requisito ou com o documento de design e achar o que falta ou sobra.

**Como fazer**
```
/revisar-cobertura docs/design-de-teste/pix-transferencia.md
/revisar-cobertura <cole a história e os critérios>
```

**Resultado esperado**
- Matriz **Regra → testes existentes** (`arquivo:linha` de cada cenário).
- Classificação em: **Lacunas** (regras, limites ou negativos sem teste), **Redundâncias** (mesma regra na UI e na API sem necessidade), **Camada errada** (regra de negócio só na UI) e **Fracos** (sem resultado verificável).
- Proposta de casos novos na tabela da skill `design-de-teste`.
- **Nenhum arquivo é alterado.**

---

### Passo 8 — `/documentar-features`

**Para quê:** gerar o relatório de casos de teste a partir de **todas** as features (mobile e Karate): um bloco por caso, com Objetivo, Pré-Condições, tabela de Passos, Resultados Esperados e Critérios de Aceitação.

**Como fazer — gerar**
```
/documentar-features
```
ou direto no terminal, na raiz do repositório:
```bash
ruby .agents/skills/documentar-features/scripts/gerar_relatorio.rb
```

| Opção | Efeito |
|---|---|
| `--saida ARQ` | Arquivo de saída (padrão `docs/relatorio-testes/relatorio-features.md`) |
| `--tipo mobile\|api\|web\|todos` | Quais features incluir (`api` = Karate e outras stacks de API) |
| `--titulo "Texto"` | Título do relatório |
| `--id-tag 'REGEX'` | Tag que já traz o ID do caso, sem `@` (padrão `CT[-_]?\d+`) |
| `--prefixo TXT` | Prefixo dos IDs sequenciais quando não há tag (padrão `CT`) |
| `--pendentes` | Imprime (JSON) os casos ainda sem enriquecimento |

**Resultado esperado**
```
Relatório gerado: docs/relatorio-testes/relatorio-features.md
  12 feature(s), 87 caso(s) — 61 mobile, 26 API; enriquecidos: 0
```
O arquivo contém: **Resumo** (features, casos, mobile/API, esquemas com variações, ignorados `@ignore`, enriquecidos), **casos por tag**, tabela de features, **índice de casos** e, para cada caso:

````markdown
## CT002 - Selecionar tipo de pedido "Para comer aqui"

**Tipo:** Mobile (Appium) · **Tags:** `@pedido` `@smoke` · **Origem:** `features/pedido/tipo_pedido.feature:12`

### Objetivo
Validar o cenário: Selecionar tipo de pedido "Para comer aqui".

### Pré-Condições
- Que o cliente abriu o aplicativo

### Passos
| Id | Ação | Resultado Esperado |
|---|---|---|
| 1 | Ele escolhe a opção "Para comer aqui" | O tipo de pedido deve ser "dine-in"<br>Ele deve ver o cardápio |

### Resultados Esperados
- O tipo de pedido deve ser "dine-in"
- Ele deve ver o cardápio

### Critérios de Aceitação
- Todas as 2 verificações do cenário são atendidas.
````
Esquemas do Cenário ganham a seção **Massa de Dados (Exemplos)**; casos Karate mostram a chamada (``Enviar `POST /usuarios` ``) e os resultados (`Status HTTP 201`, `Validar ...`). Há um exemplo completo em `.agents/skills/documentar-features/exemplo/relatorio-exemplo.md`. Para visualizar, abra o `.md` no VS Code (Ctrl+Shift+V) ou cole o conteúdo em qualquer previewer de Markdown.

**Como fazer — enriquecer (opcional, recomendado para entrega)**
1. Peça ao assistente: *"documentar-features com enriquecimento"*. Ele roda `--pendentes`, escreve **Objetivo** e **Critérios de Aceitação** para cada caso e grava em `docs/relatorio-testes/enriquecimento.json` (em lotes, por feature).
2. Gere de novo (`/documentar-features` ou o script). O JSON é aplicado automaticamente.

**Resultado esperado**
- Resposta com o resumo: `enriquecidos: N de M`.
- Objetivo e Critérios mais completos em cada caso, **somente com base no que está nas features**. O assistente **não inventa** números, tempos de resposta, mensagens ou requisitos que não estejam escritos (ex.: "carrega em menos de 3 segundos" só aparece se estiver na feature).
- Aviso no relatório se o JSON tiver entrada obsoleta (cenário renomeado ou removido).
- Nenhum `.feature` alterado.

**Regenere sempre** depois de mudar features: o relatório é um arquivo **gerado**; a fonte da verdade é o `.feature`.
