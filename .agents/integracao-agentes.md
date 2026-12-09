# Integração com o agentes-qa-hub (opcional)

> Este arquivo vai junto na instalação do kit (`.agents/`). A versão com diagrama está no repositório do kit, em `docs/INTEGRACAO-AGENTES.md`.

O **agentes-qa-hub** leva uma story do Jira até o resultado no ciclo do Zephyr, passando pelo Jenkins. O **kit** projeta e escreve os testes no padrão do repositório de automação. Juntos, fecham o caminho da story até o teste automatizado com resultado no Zephyr.

Os dois conversam **só por arquivos**, em `<pasta dos agentes>/saida/<STORY>/`. O kit não chama Jira, Zephyr nem Jenkins, e os agentes não escrevem código de teste.

| Arquivo | Quem grava | Quem lê no kit | Conteúdo |
| --- | --- | --- | --- |
| `story.json` | `npm run atena -- avaliar <STORY>` | `/projetar-testes` | Título e critérios de aceite, cada um com nota (`ok`, `atencao`, `vago`), problemas e sugestão |
| `<STORY>.feature` | o QA, com o `revisor-gherkin` | (o Zeus executa) | Cenários revisados: a fonte da verdade dos casos |
| `casos.json` | `npm run zeus -- <STORY> --feature …` | `/novo-teste-api`, `/novo-teste-web`, `/nova-feature` | Cenário → chave do caso (`PROJ-T12`), `tag` (`@PROJ-T12`) e `simulado` |
| `saida/argos/estado.json` | `npm run argos` (monitor) | `/revisar-cobertura` | Histórico de tempo e status de cada cenário; `instavel: true` quando alterna entre passar e falhar |

## Configurar

No repositório de testes onde o kit está instalado, preencha a **seção 12** do `.agents/project-profile.md`. Perfil sem essa seção (mapeado antes da 1.4.0)? Cole o modelo no fim do arquivo:

```markdown
## 12. Integração com o agentes-qa-hub (opcional) — `nenhum` se não usar
| Item | Valor no projeto |
|---|---|
| Usa o agentes-qa-hub? | `nenhum` |
| Caminho da pasta do agentes-qa-hub (relativo a este repositório ou absoluto) | `PREENCHER` (ex.: `../agentes`) |
| Formato da tag do caso no Zephyr | `PREENCHER` (padrão dos agentes: `@PROJ-T123`) |
| O título do cenário começa pela chave do caso? | `PREENCHER` (padrão dos agentes: sim) |
```

Exemplo preenchido:

| Item | Exemplo |
| --- | --- |
| Usa o agentes-qa-hub? | `sim` |
| Caminho da pasta do agentes-qa-hub | `../agentes` |
| Formato da tag do caso no Zephyr | `@PROJ-T123` |
| O título do cenário começa pela chave do caso? | `sim` |

Abra as duas pastas no mesmo workspace do Antigravity (ou rode o Gemini CLI no repositório de testes com acesso à pasta dos agentes).

## Fluxo da story ao teste

1. **Agentes:** `npm run atena -- avaliar PROJ-101` → `saida/PROJ-101/story.json`.
2. **Kit:** `/projetar-testes PROJ-101` → design com regras, técnicas, prioridade e nível (API, web, mobile, manual). Critérios vagos viram perguntas para o PO.
3. **Agentes + QA:** o `.feature` revisado em `saida/PROJ-101/PROJ-101.feature` (rascunho com `npm run atena -- PROJ-101`, revisão com o `revisor-gherkin`).
4. **Agentes:** `npm run zeus -- PROJ-101 --feature saida/PROJ-101/PROJ-101.feature`, primeiro com `DRY_RUN=true`, depois de verdade → casos no Zephyr e `casos.json`.
5. **Kit:** `/novo-teste-api` (ou web, mobile) → cada teste com a tag do caso e o título começando pela chave: `PROJ-T12 Login com sucesso`. Depois `/revisar` e o quality gate.
6. **Agentes:** o Zeus roda o job no Jenkins e grava Pass/Fail de cada caso no ciclo; o Argos vigia a pipeline e os tempos.

No agentes-qa-hub, a skill `kit-automacao` conduz esse fluxo inteiro.

## Regras

- Chave de caso só vem do `casos.json` com `"simulado": false`. Nunca invente uma.
- Sem a seção 12 preenchida, o kit funciona exatamente como antes.
- Os arquivos dos agentes não têm tokens nem a descrição completa da story; mesmo assim, ficam fora do Git do repositório de testes.
