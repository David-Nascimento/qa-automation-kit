---
name: karate-api
description: Padrão de testes de API com Karate Framework (features, Background, autenticação, schemas JSON, massa, karate-config.js, runner paralelo). Use ao criar ou revisar testes de API, validar contratos ou configurar ambientes no Karate.
---

> **Antes de usar esta skill, leia `.agents/project-profile.md`.** O projeto é gerado por um scaffold da empresa: caminhos, nomes de classes, formato de locators, métodos da classe base, tags e organização vêm do perfil. Os **princípios** desta skill valem sempre; os **exemplos de código e caminhos são ilustrativos** — traduza-os para a sintaxe e as convenções do scaffold. Em conflito, o perfil vence.


> **Guarda:** se a seção 4 do perfil estiver `nenhum`/vazia ou `KARATE_ROOT` estiver vazio no `quality-gate.conf`, este repositório **não tem Karate**: informe isso ao usuário e **pare** (não crie estrutura Karate nem sugira adicioná-la sem pedido).

# Padrão Karate do projeto

## 1. Organização
```
api/src/test/java/
├── karate-config.js
├── ApiRunnerTest.java
├── common/
│   ├── auth.feature            # @ignore — gera token
│   └── utils.js                # geradores de massa
└── usuarios/
    ├── usuarios.feature
    ├── schemas/usuario.json
    ├── schemas/erro.json
    └── data/usuario-valido.json
```

## 2. karate-config.js
```javascript
function fn() {
  var env = karate.env || 'dev';
  var urls = {
    dev: 'https://api-dev.exemplo.com',
    hml: 'https://api-hml.exemplo.com'
  };
  if (!urls[env]) karate.fail('Ambiente desconhecido: ' + env);

  var config = {
    env: env,
    baseUrl: urls[env],
    clientId: karate.properties['client.id'] || java.lang.System.getenv('CLIENT_ID'),
    clientSecret: karate.properties['client.secret'] || java.lang.System.getenv('CLIENT_SECRET'),
    utils: karate.call('classpath:common/utils.js')
  };

  karate.configure('connectTimeout', 10000);
  karate.configure('readTimeout', 30000);
  karate.configure('logPrettyRequest', true);
  return config;
}
```
Segredo **nunca** no arquivo: sempre `-Dclient.secret=...` ou variável de ambiente no CI.

## 3. Autenticação reutilizável
```gherkin
@ignore
Feature: Autenticação (utilitário)

  Scenario: Obter token
    Given url baseUrl
    And path 'oauth', 'token'
    And form field client_id = clientId
    And form field client_secret = clientSecret
    And form field grant_type = 'client_credentials'
    When method post
    Then status 200
    * def token = response.access_token
```
Use com `callonce` no `Background` para gerar o token uma vez por feature.

## 4. Feature de recurso (referência)
```gherkin
@usuarios @regressao
Feature: Gestão de usuários - API /usuarios
  Contrato e regras de criação e consulta de usuários.

  Background:
    * url baseUrl
    * def auth = callonce read('classpath:common/auth.feature')
    * header Authorization = 'Bearer ' + auth.token
    * def usuarioSchema = read('schemas/usuario.json')
    * def erroSchema = read('schemas/erro.json')

  @smoke @positivo @contrato
  Scenario: Criar usuário com dados válidos retorna 201 e o usuário criado
    * def payload = read('data/usuario-valido.json')
    * set payload.email = utils.emailUnico()
    Given path 'usuarios'
    And request payload
    When method post
    Then status 201
    And match response == usuarioSchema
    And match response.email == payload.email

  @negativo
  Scenario: Criar usuário com e-mail já cadastrado retorna 409
    # o cenário cria o próprio usuário: não depende de outro cenário nem de massa pré-existente
    * def payload = read('data/usuario-valido.json')
    * set payload.email = utils.emailUnico()
    Given path 'usuarios'
    And request payload
    When method post
    Then status 201
    # repete o mesmo payload: o e-mail agora já existe
    Given path 'usuarios'
    And request payload
    When method post
    Then status 409
    And match response == erroSchema
    And match response.mensagem contains 'já cadastrado'

  @negativo
  Scenario Outline: Criar usuário sem <campo> retorna 400
    * def payload = read('data/usuario-valido.json')
    * remove payload.<campo>
    Given path 'usuarios'
    And request payload
    When method post
    Then status 400
    And match response == erroSchema

    Examples:
      | campo |
      | nome  |
      | email |

  @negativo
  Scenario: Consultar usuário sem token retorna 401
    * configure headers = null
    Given path 'usuarios', 'qualquer-id'
    And header Authorization = null
    When method get
    Then status 401
```

## 5. Schemas com fuzzy matching
```json
{
  "id": "#uuid",
  "nome": "#string",
  "email": "#regex .+@.+\\..+",
  "idade": "##number",
  "ativo": "#boolean",
  "criadoEm": "#string",
  "enderecos": "#[] #object"
}
```
- `##` = campo opcional/nullable.
- Listas: `match each response.itens == itemSchema`.
- Nunca fixe valores voláteis (datas, ids) no schema.

## 6. utils.js (massa)
```javascript
function() {
  return {
    emailUnico: function() {
      return 'qa+' + java.util.UUID.randomUUID().toString().substring(0, 8) + '@exemplo.com';
    },
    cpfAleatorio: function() { /* gerador válido */ }
  };
}
```

## 7. Runner
```java
class ApiRunnerTest {
    @Test
    void executarSuite() {
        Results results = Runner.path("classpath:")
                .tags("~@ignore", "~@manual")
                .outputCucumberJson(true)
                .parallel(Integer.parseInt(System.getProperty("threads", "5")));
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
```
Execução: `mvn test -Dkarate.env=hml -Dkarate.options="--tags @smoke"`.

## 8. Checklist
- [ ] Título de `Feature`/`Scenario` em português, descritivo, com resultado esperado.
- [ ] `url baseUrl` e auth via `callonce` no `Background`.
- [ ] Nenhum URL/token/senha hardcoded.
- [ ] Todo cenário: `status` + `match` com schema.
- [ ] Negativos relevantes (400/401/403/404/409/422) validando corpo de erro.
- [ ] Massa única quando o recurso exige (e‑mail, CPF).
- [ ] Cenários independentes (cada um cria o que consulta/apaga).
- [ ] Sem `print` esquecido, sem `@wip`/`@focus`.
- [ ] Features utilitárias marcadas com `@ignore`.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:9284de5909 -->
