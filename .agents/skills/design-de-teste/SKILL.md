---
name: design-de-teste
description: Projeta testes a partir de requisitos (história de usuário, critérios de aceite, regra de negócio, contrato/Swagger) usando técnicas formais (partição de equivalência, valor limite, tabela de decisão, transição de estado, pairwise, risco). Gera matriz de rastreabilidade, casos priorizados e a decisão de nível de automação (API, mobile, web, performance ou manual). Use antes de escrever .feature, ao receber uma história nova, ou ao avaliar cobertura.
---

> **Antes de usar esta skill, leia `.agents/project-profile.md`** (seção 7 — Design de teste, e seção 3 — tags). Local de entrega, ferramenta de gestão de testes, tags obrigatórias e matriz de risco da empresa vêm de lá e vencem os padrões abaixo.

# Design de teste

Objetivo: **cobertura máxima com o menor número de casos**, rastreável até o requisito, com decisão consciente do que automatizar e em qual camada. A saída desta skill é a entrada das skills `gherkin-bdd` (mobile) e `karate-api` (API).

## Fluxo (siga a ordem)

### 1. Entender e questionar o requisito
- Extraia as **regras de negócio** numeradas (`R1`, `R2`...) — uma regra, uma frase testável. Se o requisito diz "deve ser rápido" ou "válido", isso ainda não é regra: vira pergunta.
- Liste **ambiguidades e lacunas** como perguntas objetivas ("o limite de R$ 1.000 é inclusivo?", "o que acontece sem rede?"). Não invente a resposta: marque `ASSUMIDO` se precisar seguir e registre a premissa.
- Identifique: atores/perfis, pré-condições, dados de entrada (tipos, faixas, obrigatoriedade), saídas, estados, integrações, plataformas (Android/iOS), canais (UI/API).

### 2. Escolher as técnicas pelo tipo de requisito
| O requisito tem... | Técnica | Detalhe em |
|---|---|---|
| Campos com faixas/conjuntos de valores | Partição de equivalência + Valor limite | `references/tecnicas.md` §1–2 |
| Várias condições que combinadas decidem o resultado | Tabela de decisão | §3 |
| Ciclo de vida / status que muda | Transição de estado | §4 |
| Muitos parâmetros independentes (plataforma, idioma, rede...) | Pairwise (combinatório) | §5 |
| Jornada do usuário ponta a ponta | Casos de uso / fluxo principal + alternativos + exceção | §6 |
| Áreas sem regra clara ou histórico de bug | Adivinhação de erros / checklists | §7 |
| Requisito de desempenho, capacidade ou SLO | Modelagem de carga + critérios (skill `testes-de-performance`, seção 1) | — |
| Tudo acima, para decidir o que priorizar | Risco (impacto × probabilidade) | §8 |

Combine técnicas: uma história normalmente pede 2 ou 3.

### 3. Derivar as condições de teste
Aplique cada técnica e produza **condições** (o que variar) antes dos casos. Agrupe condições equivalentes — um caso por classe/limite/linha de decisão, não um por valor imaginável.

### 4. Aplicar os checklists da plataforma
**Mobile (Appium)** — verifique quais se aplicam e gere casos só para os relevantes:
permissões (conceder/negar/revogar), interrupções (ligação, notificação, bateria baixa), conectividade (offline, lenta, troca Wi‑Fi/4G), ciclo de vida (background/foreground, matar o app), rotação e tamanhos de tela, teclado/autofill, deep link/push, biometria, versões de SO, idioma/região/fuso, acessibilidade básica (rótulos, foco).

**API (Karate)** — contrato e campos (obrigatório, tipo, tamanho, formato, nulo), status codes (2xx/4xx/5xx esperados), autenticação e autorização (sem token, token expirado, perfil sem permissão, acesso a recurso de outro usuário), idempotência e duplicidade (409), paginação/filtros/ordenação, limites de payload, concorrência, rate limit, erros de dependência (timeout/indisponibilidade), consistência após a escrita (GET depois de POST).

**Web (Playwright/Cypress/Selenium)** — navegadores e viewports alvo, navegação (voltar/atualizar/deep link), sessão expirada, formulários (validação no cliente x servidor, autofill, upload), estados (carregando/vazio/erro), acessibilidade básica (rótulos, foco, teclado), i18n/fuso, janelas/abas, cookies/consentimento, concorrência (duas abas).

**Performance (k6/JMeter)** — antes de casos, defina objetivo (carga, estresse, pico, soak), perfil real, SLOs (p95/p99, taxa de erro, vazão), ambiente e massa; cada cenário de carga vira um caso com critério mensurável. Nunca invente a meta: pergunta ou `ASSUMIDO`.

### 5. Priorizar por risco
`Prioridade = Impacto × Probabilidade` (use a matriz da empresa, se o perfil tiver; senão):
| | Impacto alto (dinheiro, dados, segurança, bloqueio de uso) | Impacto médio | Impacto baixo |
|---|---|---|---|
| **Falha provável** (área nova/complexa/histórico de bug) | P1 | P1 | P2 |
| **Falha possível** | P1 | P2 | P3 |
| **Falha improvável** | P2 | P3 | P3 |

### 6. Decidir o nível e a automação
Teste **na camada mais baixa que consegue pegar o defeito**.
| Onde | Quando | Exemplos |
|---|---|---|
| **API** (Karate, REST Assured, Postman, pytest) | Regra de negócio, validação de campos, contratos, permissões, combinações de dados, erros | limite de valor, campo obrigatório, 401/403/409/422 |
| **Mobile (Appium)** | Comportamento que só existe na tela/dispositivo e as jornadas críticas | fluxo ponta a ponta de P1, permissão do SO, biometria, deep link, navegação |
| **Web (Playwright/Cypress/Selenium)** | Comportamento que só existe no navegador e as jornadas críticas | fluxo de compra/login P1, navegação, validação no cliente, compatibilidade de navegador |
| **Performance (k6/JMeter)** | Requisito de tempo, vazão ou capacidade; risco de degradação sob carga | p95 do checkout sob carga esperada, limite de capacidade, soak de vazamento |
| **Manual/exploratório** | Usabilidade e aparência, cenário raro/caro, requisito ainda instável, único uso | layout, animação, "sentir" o fluxo |
| **Não testar aqui** | Já coberto em unitário/contrato, sem risco próprio nesta camada | validação de função pura |

Marque **Automatizar = Sim** quando: P1/P2 **e** determinístico **e** dados controláveis **e** reaproveitado em regressão **e** estável. Regra prática: poucas jornadas na UI (`@smoke` só com P1 do caminho feliz), muita regra na API. Se a mesma regra já está na API, **não repita na UI** — a UI só confirma que o resultado aparece.

### 7. Entregar no formato padrão
Salve em `docs/design-de-teste/<id-ou-slug>.md` (ou onde o perfil, seção 7, definir):

```markdown
# Design de teste — <história/funcionalidade>
Fonte: <link/ID> · Data: <AAAA-MM-DD> · Status: rascunho | revisado

## 1. Regras de negócio
| ID | Regra |
|---|---|
| R1 | ... |

## 2. Ambiguidades e premissas
| # | Pergunta | Resposta/Premissa | Status |
|---|---|---|---|
| Q1 | O limite é inclusivo? | ASSUMIDO: sim (≤ R$ 1.000,00) | aberta |

## 3. Técnicas aplicadas
VL + PE em "valor"; Tabela de decisão em "elegibilidade"; Transição de estado em "status do pedido".

## 4. Casos de teste
| ID | Regra | Técnica | Condição / dados | Resultado esperado | Prio | Nível | Automatizar |
|---|---|---|---|---|---|---|---|
| CT-01 | R1 | VL | valor = 1.000,00 | aprovado | P1 | API | Sim |
| CT-02 | R1 | VL | valor = 1.000,01 | recusado: "acima do limite" | P1 | API | Sim |
| CT-03 | R1,R4 | Fluxo | transferir com saldo suficiente | comprovante exibido | P1 | Mobile | Sim (@smoke) |

## 5. Rastreabilidade
R1 → CT-01, CT-02, CT-03 · R2 → ... (toda regra precisa de ao menos 1 caso; senão, justifique)

## 6. Fora de escopo e riscos
- ...

## 7. Cenários a automatizar (títulos já no padrão Gherkin)
**Mobile:** "Transferência com saldo suficiente exibe o comprovante"
**API:** "Transferir valor igual ao limite retorna 201" · "Transferir valor acima do limite retorna 422"
**Web:** "Transferência com saldo suficiente exibe o comprovante"
**Performance:** "Consulta de extrato mantém p95 abaixo de 500 ms com 30 req/s" (meta vinda do requisito ou marcada `ASSUMIDO`)
```

### 8. Passar o bastão
- Cenários Mobile → skill `revisor-gherkin` (escrita) + `gherkin-bdd`, reaproveitando steps existentes.
- Cenários API → skill `revisor-karate-api` + `karate-api` (Karate) ou `revisor-api-outras-stacks` + `api-outras-stacks` (REST Assured, Postman, pytest).
- Cenários Web → skill `revisor-web-e2e` + `web-e2e` (e `revisor-gherkin`/`revisor-bdd-outras-linguagens` se o projeto usa Gherkin no web).
- Cenários de Performance → skill `revisor-performance` + `testes-de-performance`.
- Preserve o **ID do caso** como tag/comentário se o perfil exigir rastreabilidade (ex.: `@CT-01`), e as tags obrigatórias da empresa.

## Anti-padrões
| ❌ Evite | ✅ Faça |
|---|---|
| Um caso por valor imaginável | Um caso por classe de equivalência e por limite |
| Só caminho feliz | Pelo menos 1 negativo por regra de validação e os limites |
| Resultado esperado vago ("funciona") | Valor/mensagem/estado observável e verificável |
| Duplicar a mesma regra na UI e na API | Regra na API; UI só na jornada |
| Inventar resposta para requisito ambíguo | Registrar como pergunta; marcar `ASSUMIDO` |
| Combinar tudo com tudo | Pairwise para parâmetros independentes |
| Caso sem origem | Todo caso aponta para uma regra (`R#`) |
| Automatizar tudo | Aplicar o critério do passo 6 |

## Checklist de qualidade do design
- [ ] Toda regra tem ≥ 1 caso; todo caso aponta para uma regra.
- [ ] Limites cobertos (mínimo, máximo, logo abaixo e logo acima) onde há faixa.
- [ ] Negativos para cada validação; permissões e estados inválidos cobertos.
- [ ] Ambiguidades registradas e premissas explícitas.
- [ ] Resultado esperado observável em todos os casos.
- [ ] Prioridade e nível definidos; justificativa para o que **não** será automatizado.
- [ ] Sem repetição da mesma regra em camadas diferentes.
- [ ] Checklists de plataforma aplicados só onde fazem sentido.
- [ ] Títulos de cenário já seguem o padrão do `gherkin-bdd`.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:4714bbe21a -->
