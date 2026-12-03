# Relatório de Casos de Teste (exemplo)

Gerado em 2026-10-16 13:16 a partir de 2 arquivo(s) `.feature`. Este arquivo é gerado: edite as features (ou o `enriquecimento.json`) e gere novamente.

## Resumo

| Indicador | Valor |
|---|---|
| Features | 2 |
| Casos de teste (cenários) | 4 |
| Mobile / API | 2 / 2 |
| Esquemas do Cenário (com Exemplos) | 1 (2 variações) |
| Cenários ignorados (`@ignore`) | 1 |
| Casos com Objetivo/Critérios enriquecidos | 0 de 4 |

### Casos por tag

| Tag | Casos |
|---|---|
| `@mobile` | 2 |
| `@pedido` | 2 |
| `@smoke` | 2 |
| `@usuarios` | 2 |
| `@CT002` | 1 |
| `@negativo` | 1 |
| `@positivo` | 1 |

### Features

| Feature | Tipo | Casos | Arquivo |
|---|---|---|---|
| Tipo de pedido | Mobile | 2 | `mobile/features/pedido/tipo_pedido.feature` |
| Gestão de usuários - API /usuarios | API | 2 | `api/src/test/java/usuarios/usuarios.feature` |

### Índice de casos

**Tipo de pedido**

- CT002 — Selecionar tipo de pedido "Para comer aqui"
- CT001 — Pedido bloqueado com carrinho inválido | com pipe

**Gestão de usuários - API /usuarios**

- CT003 — Criar usuário com dados válidos retorna 201
- CT004 — Consultar usuário inexistente retorna 404

---

# Tipo de pedido

> Para escolher como vou consumir
> Como cliente
> Quero selecionar o tipo do pedido

## CT002 - Selecionar tipo de pedido "Para comer aqui"

**Tipo:** Mobile (Appium) · **Tags:** `@pedido` `@mobile` `@CT002` `@smoke` `@positivo` · **Origem:** `mobile/features/pedido/tipo_pedido.feature:12`

### Objetivo

Validar o cenário: Selecionar tipo de pedido "Para comer aqui".

### Pré-Condições

- Que o cliente abriu o aplicativo
- Que o cliente está na tela inicial

### Passos

| Id | Ação | Resultado Esperado |
|---|---|---|
| 1 | Ele escolhe a opção "Para comer aqui" | O tipo de pedido deve ser "dine-in"<br>Ele deve ver o cardápio |

### Resultados Esperados

- O tipo de pedido deve ser "dine-in"
- Ele deve ver o cardápio

### Critérios de Aceitação

- Todas as 2 verificações do cenário são atendidas.

---

## CT001 - Pedido bloqueado com carrinho inválido | com pipe

**Tipo:** Mobile (Appium) · **Tags:** `@pedido` `@mobile` `@negativo` · **Origem:** `mobile/features/pedido/tipo_pedido.feature:19`

### Objetivo

Validar o cenário: Pedido bloqueado com carrinho inválido | com pipe.

### Pré-Condições

- Que o cliente abriu o aplicativo
- Que o carrinho contém: — dados: item=Burger, qtd=2; item=Batata, qtd=1

### Passos

| Id | Ação | Resultado Esperado |
|---|---|---|
| 1 | Ele tenta finalizar com <situacao> | Ele deve ver a mensagem "<mensagem>" |

### Resultados Esperados

- Ele deve ver a mensagem "<mensagem>"

### Critérios de Aceitação

- A verificação do cenário é atendida.
- O resultado vale para cada uma das 2 combinações de Exemplos.

### Massa de Dados (Exemplos)

| situacao | mensagem |
|---|---|
| cartão vencido | Cartão expirado |
| sem saldo | Saldo insuficiente |

---

# Gestão de usuários - API /usuarios

## CT003 - Criar usuário com dados válidos retorna 201

**Tipo:** API (Karate) · **Tags:** `@usuarios` `@smoke` · **Origem:** `api/src/test/java/usuarios/usuarios.feature:9`

### Objetivo

Validar o cenário: Criar usuário com dados válidos retorna 201.

### Pré-Condições

- `def auth = callonce read('classpath:common/auth.feature')`
- `def payload = read('data/usuario-valido.json')`

### Passos

| Id | Ação | Resultado Esperado |
|---|---|---|
| 1 | Enviar `POST /usuarios` (headers: Authorization; corpo: `payload`) | Status HTTP 201<br>Validar `match response == read('schemas/usuario.json')`<br>Capturar `def id = response.id` |

### Resultados Esperados

- Status HTTP 201
- Validar `match response == read('schemas/usuario.json')`
- Capturar `def id = response.id`

### Critérios de Aceitação

- Todas as 3 verificações do cenário são atendidas.

---

## CT004 - Consultar usuário inexistente retorna 404

**Tipo:** API (Karate) · **Tags:** `@usuarios` · **Origem:** `api/src/test/java/usuarios/usuarios.feature:19`

### Objetivo

Validar o cenário: Consultar usuário inexistente retorna 404.

### Pré-Condições

- `def auth = callonce read('classpath:common/auth.feature')`

### Passos

| Id | Ação | Resultado Esperado |
|---|---|---|
| 1 | Enviar `GET /usuarios/nao-existe` (parâmetros: expand = true) | Status HTTP 404<br>Validar `match response.mensagem contains 'não encontrado'` |

### Resultados Esperados

- Status HTTP 404
- Validar `match response.mensagem contains 'não encontrado'`

### Critérios de Aceitação

- Todas as 2 verificações do cenário são atendidas.

---

