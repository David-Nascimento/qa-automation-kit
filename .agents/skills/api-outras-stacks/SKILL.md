---
name: api-outras-stacks
description: Padrão de testes de API REST com REST Assured (Java), Postman/Newman e pytest + requests (Python), para projetos que não usam Karate. Use ao criar ou revisar testes de API nessas stacks: contrato, autenticação, negativos, massa, configuração por ambiente e execução em CI.
---

> **Antes de usar esta skill, leia `.agents/project-profile.md`** (seção 9 — API, outras stacks). Ferramenta, linguagem, caminhos, convenções e regras da empresa vêm de lá e **vencem** os exemplos. Os **princípios** valem sempre.

> **Guarda:** se a seção 9 do perfil estiver `nenhum`/vazia ou `API_ALT_ROOT` vazio no `quality-gate.conf`, não há API fora do Karate: informe e **pare**. Para Karate use a skill `karate-api`.

# Padrão de testes de API (REST Assured · Postman/Newman · pytest + requests)

Detalhes por ferramenta em `references/` (leia só a do projeto): `references/rest-assured.md` · `references/postman-newman.md` · `references/pytest-requests.md`.

## 1. Princípios (valem para qualquer ferramenta)
1. **Todo teste valida status e corpo.** Status sozinho não prova o contrato. Valide estrutura (JSON Schema/modelo tipado) e os valores que importam para a regra.
2. **Sem hardcode**: URL base, tokens, usuários e segredos vêm de configuração/ambiente (propriedades, variáveis de ambiente, environment do Postman). Nada de segredo no repositório nem em coleção exportada.
3. **Independência**: cada teste cria o que consulta/altera/apaga; dados únicos quando o recurso exige unicidade (e-mail, CPF, número de pedido).
4. **Negativos relevantes**: 400, 401, 403, 404, 409, 422 aplicáveis ao endpoint, validando também o **corpo do erro**.
5. **Contrato reutilizável**: um schema/modelo por recurso, reutilizado entre testes; não copie JSON de resposta para dentro do teste.
6. **Autenticação centralizada**: obtenção de token em um ponto (spec base, fixture, pré-request da coleção), com cache enquanto válido.
7. **Timeouts explícitos**: toda chamada tem timeout de conexão/leitura. (Em `requests`, **não há timeout por padrão**: uma chamada pode travar o pipeline.)
8. **Sem lógica nos testes**: sem `if`/loops que decidem o que afirmar; variação de dados por parametrização.
9. **Mensagens de falha úteis**: ao falhar, o relatório mostra requisição e resposta (log em falha, não em todo teste).
10. **Execução em CI**: comando único, saída em formato de relatório (JUnit XML), código de saída ≠ 0 se algum teste falhar.

## 2. Anatomia de um teste (pseudocódigo)
```
dado   um usuário novo (massa própria, e-mail único)
quando POST /usuarios com o payload
então  status == 201
e      corpo respeita o schema "usuario"
e      corpo.email == payload.email
```
Negativo: mesmo payload repetido → `status == 409` e corpo respeita o schema "erro" com a mensagem esperada.

## 3. Design
Casos, limites e prioridade vêm da skill `design-de-teste` (use os casos `API` + `Automatizar = Sim`). Preserve o ID do caso (`CT-xx`) no nome/tag do teste conforme o perfil.

## 4. Checklist rápido
- [ ] Ferramenta e convenções do perfil (seção 9); mesmo estilo dos testes existentes.
- [ ] Status **e** corpo (schema) em todo teste; negativos com corpo de erro.
- [ ] Nenhuma URL/token/senha no código ou na coleção exportada.
- [ ] Massa própria e única; testes independentes e sem ordem implícita.
- [ ] Timeout definido; autenticação em um ponto único.
- [ ] Execução em CI com relatório JUnit.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:6550a776a1 -->
