---
name: gherkin-bdd
description: Padrão oficial de escrita Gherkin/BDD do projeto (Cucumber mobile ou web em qualquer linguagem, e Karate). Use sempre que for criar, revisar ou reescrever arquivos .feature, ou quando o usuário pedir cenários, critérios de aceite ou "melhorar a escrita".
---

> **Antes de usar esta skill, leia `.agents/project-profile.md`.** O projeto é gerado por um scaffold da empresa: caminhos, nomes de classes, formato de locators, métodos da classe base, tags e organização vêm do perfil. Os **princípios** desta skill valem sempre; os **exemplos de código e caminhos são ilustrativos** — traduza-os para a sintaxe e as convenções do scaffold. Em conflito, o perfil vence.


# Padrão Gherkin do projeto

## 1. Princípios
1. **Declarativo, não imperativo** — descreva *o quê* o usuário faz e *o quê* espera, nunca *como* a UI funciona.
2. **Uma regra de negócio por cenário** — se o título precisa de "e", são dois cenários.
3. **Linguagem do negócio** — o PO deve entender sem ler código. Nada de ids, xpaths, nomes de botões técnicos, status HTTP em feature mobile.
4. **Cenário independente** — roda sozinho, em qualquer ordem, prepara a própria massa.
5. **Terceira pessoa ou persona** — "o cliente", "a Maria (cliente premium)". Evite "eu".
6. **Passos reaproveitáveis** — antes de escrever um passo novo, procure um existente com o mesmo sentido.

## 1b. Idioma: palavras-chave x texto dos passos
São duas escolhas **independentes**, ambas definidas pelo perfil (seção 3). Um projeto pode usar `# language: en` (palavras-chave em inglês) com passos escritos em português. Detecte pelas features existentes e **copie**; nunca converta.

| Português | Inglês |
|---|---|
| Funcionalidade | Feature |
| Contexto | Background |
| Cenário | Scenario |
| Esquema do Cenário | Scenario Outline |
| Exemplos | Examples |
| Dado / Quando / Então / E / Mas | Given / When / Then / And / But |

Exemplo (palavras-chave em inglês, texto em português):
```gherkin
# language: en
@login @mobile
Feature: Login no aplicativo
  Scenario: Login com credenciais válidas
    Given que o cliente está na tela de login
    When ele informa credenciais válidas
    Then deve ver a tela inicial
```
Os templates abaixo estão em português; troque só as palavras-chave se o perfil indicar inglês.

## 2. Estrutura do arquivo (mobile)
```gherkin
# language: pt
@login @mobile
Funcionalidade: Login no aplicativo
  Para acessar minha conta com segurança
  Como cliente cadastrado
  Quero entrar no aplicativo com e-mail e senha

  Contexto:
    Dado que o cliente está na tela de login

  @smoke @positivo
  Cenário: Login com credenciais válidas leva à tela inicial
    Quando ele faz login com credenciais válidas
    Então ele deve ver a tela inicial com seu nome

  @negativo
  Cenário: Login com senha incorreta exibe mensagem de erro
    Quando ele faz login com a senha incorreta
    Então ele deve ver a mensagem "E-mail ou senha inválidos"
    E deve continuar na tela de login

  @negativo
  Esquema do Cenário: Login bloqueado por dados obrigatórios ausentes
    Quando ele tenta fazer login sem informar o <campo>
    Então ele deve ver a mensagem "<mensagem>"

    Exemplos:
      | campo  | mensagem                |
      | e-mail | Informe seu e-mail      |
      | senha  | Informe sua senha       |
```

### Ordem e responsabilidade dos passos
| Palavra | Papel | Tempo verbal |
|---|---|---|
| `Dado` | Estado inicial / pré‑condição | presente ou passado ("que o cliente está", "que existe um pedido") |
| `Quando` | **Uma** ação do ator | presente ("ele faz login") |
| `Então` | Resultado observável | "deve ver", "deve receber" |
| `E` / `Mas` | Continua o bloco anterior | igual ao bloco |

Regras: um único bloco `Quando` por cenário; `Então` obrigatório; no máximo **~7 passos** por cenário; `Contexto` só com pré‑condições comuns a **todos** os cenários (no máximo 3 passos).

## 3. Anti‑padrões (e como corrigir)

| ❌ Evite | ✅ Prefira | Por quê |
|---|---|---|
| `Quando eu clico no botão "btn_login"` | `Quando ele faz login com credenciais válidas` | Detalhe de UI / imperativo |
| `E preencho o campo email com "a@b.com"` <br> `E preencho a senha com "123"` <br> `E clico em entrar` | `Quando ele faz login como "cliente premium"` | Script de cliques; quebra se a tela mudar |
| `Então o sistema deve funcionar corretamente` | `Então ele deve ver o saldo atualizado para R$ 150,00` | Resultado não verificável |
| `Cenário: Teste 1` / `Cenário: Validar login` | `Cenário: Login com senha expirada solicita troca de senha` | Título deve dizer contexto + resultado |
| `Dado ... Quando ... Então ... Quando ... Então` | Dois cenários | Mais de uma regra |
| `Então aguardo 5 segundos` | (remova; espera é implementação) | Detalhe técnico |
| `Dado que estou logado` repetido em todo cenário | Mover para `Contexto` | Duplicação |
| `Então o status code deve ser 200` em feature mobile | `Então o pedido deve aparecer como "Confirmado"` | Vazamento técnico |
| Dados sensíveis reais (CPF, senha) na feature | Persona/alias: `"cliente premium"` resolvido em `data/*.yml` | Segurança e manutenção |

## 4. Padrão de títulos
- **Funcionalidade**: substantivo de capacidade — `Transferência via Pix`, `Cadastro de endereço`.
- **Cenário**: `<ação/contexto> <condição> <resultado esperado>`
  - `Transferência Pix com saldo insuficiente é recusada`
  - `Cadastro de endereço com CEP inválido exibe alerta`
- Títulos únicos no projeto.

## 5. Tags padronizadas
> As tags obrigatórias e de execução da empresa estão no perfil (seção 3) e **substituem** esta tabela. Use-a só para o que o perfil não definir.

| Tag | Uso |
|---|---|
| `@smoke` | Caminho crítico, roda em todo PR |
| `@regressao` | Suíte completa |
| `@positivo` / `@negativo` | Tipo do cenário |
| `@<dominio>` | `@login`, `@pix`, `@usuarios` (na Funcionalidade) |
| `@android` / `@ios` | Só quando o cenário é exclusivo de uma plataforma |
| `@manual` | Documentado mas não automatizado |
| `@bug-<id>` | Cenário ligado a defeito conhecido |
| `@wip`, `@focus` | **Proibidas** em branch principal |

## 6. Tabelas e Esquemas
- `Esquema do Cenário` só quando **a mesma regra** varia por dados. Se o resultado muda de natureza, são cenários diferentes.
- Cabeçalhos de `Exemplos` em minúsculas e em português; valores alinhados.
- Prefira até ~6 linhas de exemplos; mais que isso, mova para dados e teste por contrato/unidade.
- Data tables para estruturas (`Dado que o carrinho contém:`), alinhadas com `|`.

## 7. Gherkin no Karate
O Karate usa Gherkin como DSL técnica; as regras de negócio valem para **títulos e organização**, não para os passos `*`.
```gherkin
@usuarios @regressao
Feature: Gestão de usuários - API /usuarios

  Background:
    * url baseUrl
    * def auth = callonce read('classpath:common/auth.feature')
    * header Authorization = 'Bearer ' + auth.token

  @smoke @positivo
  Scenario: Criar usuário com dados válidos retorna 201 e o usuário criado
    * def payload = read('data/usuario-valido.json')
    Given path 'usuarios'
    And request payload
    When method post
    Then status 201
    And match response == read('schemas/usuario.json')
```
- Keywords em inglês (Karate não interpreta `# language: pt`), títulos em português.
- Use `Given/When/Then` para a chamada principal e `*` para preparação.

## 8. Checklist de revisão (use item a item)
- [ ] Palavras-chave (`# language:`) e idioma do texto dos passos conforme o perfil; iguais aos das features existentes.
- [ ] Funcionalidade tem narrativa (Para / Como / Quero) ou descrição clara.
- [ ] Títulos de cenário descritivos e únicos.
- [ ] Nenhum passo menciona elemento de UI, id, xpath, tempo de espera ou detalhe técnico.
- [ ] Exatamente um bloco `Quando`; `Então` presente e verificável.
- [ ] ≤ 7 passos por cenário; `Contexto` ≤ 3 passos e comum a todos.
- [ ] Ator consistente no arquivo (não alternar "eu" / "o usuário" / "ele").
- [ ] Passos reaproveitam frases já existentes nos step definitions do projeto.
- [ ] `Esquema do Cenário` apenas para variação de dados da mesma regra.
- [ ] Tags obrigatórias da empresa presentes (perfil); nenhuma tag proibida.
- [ ] Sem dados sensíveis reais.
- [ ] Indentação de 2 espaços, tabelas alinhadas, sem espaço no fim da linha.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:c221a177dd -->
