# Técnicas de design de teste — guia de consulta

Exemplos neutros de domínio (transferência, pedido, cupom). Adapte aos nomes e regras do projeto.

## 1. Partição de equivalência (PE)
**Ideia:** dividir as entradas em classes em que todos os valores devem se comportar igual; testar **um representante por classe** (válidas e inválidas).

Exemplo — campo "valor da transferência" (aceita 0,01 a 1.000,00; 2 casas decimais):
| Classe | Tipo | Representante |
|---|---|---|
| 0,01 ≤ v ≤ 1.000,00 | válida | 250,00 |
| v < 0,01 (zero/negativo) | inválida | 0,00 / -5,00 |
| v > 1.000,00 | inválida | 1.500,00 |
| mais de 2 casas decimais | inválida | 10,999 |
| não numérico | inválida | "abc" |
| vazio | inválida | (vazio) |

Dica: classes **inválidas nunca se combinam** no mesmo caso — uma inválida por vez, para saber qual causou a falha.

## 2. Análise de valor limite (AVL)
**Ideia:** defeitos se concentram nas bordas. Para cada faixa, teste o limite e os vizinhos.
- 2 valores: o limite e o primeiro valor fora.
- 3 valores (recomendado para P1): logo abaixo, no limite, logo acima.

Mesmo exemplo (faixa 0,01–1.000,00): `0,00 · 0,01 · 0,02 · 999,99 · 1.000,00 · 1.000,01`.
Aplique também a: tamanho de texto (mín./máx. de caracteres), quantidade de itens, datas (hoje, ontem, amanhã, fim de mês, ano bissexto), horários de corte (23:59 / 00:00), paginação (última página, página vazia).

## 3. Tabela de decisão
**Ideia:** quando **combinações de condições** determinam a ação. Cada coluna (regra) vira um caso.

Exemplo — desconto por cupom:
| Condição | R1 | R2 | R3 | R4 | R5 |
|---|---|---|---|---|---|
| Cupom válido | S | S | S | N | S |
| Cliente premium | S | S | N | — | N |
| Pedido ≥ R$ 100 | S | N | S | — | N |
| **Ação** | desc. 20% | desc. 10% | desc. 10% | recusa cupom | recusa (mínimo) |

Passos: listar condições → listar ações → enumerar combinações → **simplificar** (`—` = indiferente) → um caso por coluna. Verifique combinações impossíveis e combinações **faltando** (lacuna no requisito = pergunta).

## 4. Transição de estado
**Ideia:** o sistema tem estados e eventos que mudam o estado. Cubra transições válidas **e inválidas**.

Exemplo — pedido: `Criado → Pago → Enviado → Entregue` e `Criado|Pago → Cancelado`.
| De \ Evento | pagar | enviar | entregar | cancelar |
|---|---|---|---|---|
| Criado | Pago | ✗ | ✗ | Cancelado |
| Pago | ✗ | Enviado | ✗ | Cancelado |
| Enviado | ✗ | ✗ | Entregue | ✗ |
| Entregue | ✗ | ✗ | ✗ | ✗ |

Cobertura mínima: **todas as transições válidas** (0‑switch) + **cada transição inválida rejeitada** (✗ → erro/estado inalterado). Para P1, adicione sequências de 2 transições (1‑switch).

## 5. Pairwise (combinatório)
**Ideia:** a maioria dos defeitos vem da interação de **até 2 parâmetros**. Gerar um conjunto que cubra todos os pares reduz drasticamente os casos.

Exemplo: plataforma (Android, iOS) × versão do SO (N, N‑1, N‑2) × idioma (pt, en) × rede (Wi‑Fi, 4G, lenta) = 36 combinações completas → ~9 casos com pairwise.
Ferramentas: PICT (Microsoft), AllPairs, `pairwise`/`allpairs` em Ruby/Python. Sempre acrescente manualmente as combinações **de risco conhecido** (ex.: iOS mais antigo + rede lenta).

## 6. Casos de uso / fluxo
**Ideia:** cobrir o **fluxo principal**, os **alternativos** e os de **exceção** de uma jornada.
- Principal: o caminho feliz de ponta a ponta (candidato a `@smoke`).
- Alternativos: variações legítimas (pagar com saldo vs. cartão; já logado vs. deslogado).
- Exceção: falhas esperadas (saldo insuficiente, sessão expirada, sem rede).
Cada fluxo vira um cenário; os passos viram frases declarativas (ver `gherkin-bdd`).

## 7. Adivinhação de erros e checklists
**Ideia:** usar experiência e histórico de bugs.
- Entradas hostis: vazio, espaços, emoji, acentos, texto muito longo, caracteres especiais, SQL/HTML/script como texto, duplo clique/duplo envio, voltar/avançar.
- Estado: dados antigos/migrados, usuário novo vs. antigo, perfil sem permissão, conta bloqueada.
- Tempo: expiração de sessão/token, fuso, virada de dia, horário de verão.
- Falhas: timeout, resposta 5xx, resposta vazia/parcial, reentrega, duplicidade.
- Use o histórico do time: bugs antigos da área viram casos de regressão.

## 8. Teste baseado em risco
1. Liste **riscos** (o que pode dar errado e quanto custa): financeiro, segurança/privacidade, legal, reputação, bloqueio de uso.
2. Estime **probabilidade** (complexidade, mudança recente, dependências, histórico).
3. Priorize (P1/P2/P3 — ver tabela na `SKILL.md`) e dimensione a profundidade: P1 → AVL 3 valores + negativos + permissões; P2 → PE + limites principais; P3 → caminho feliz/exploratório.

## Escolha rápida
| Se vejo... | Uso |
|---|---|
| "entre X e Y", "máximo de", "obrigatório" | PE + AVL |
| "se... e... então...", regras de elegibilidade/preço/permissão | Tabela de decisão |
| "status", "etapa", "pode cancelar apenas se..." | Transição de estado |
| Lista de plataformas/idiomas/configurações | Pairwise |
| "o usuário faz A, depois B, depois C" | Casos de uso |
| Área crítica sem regra escrita | Adivinhação de erros + risco |
