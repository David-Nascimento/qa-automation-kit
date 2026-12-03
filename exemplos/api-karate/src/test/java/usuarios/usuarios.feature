@api @usuarios
Feature: Usuários

  Background:
    * url baseUrl

  @smoke
  Scenario: Listar usuários da página 1
    Given path 'users'
    And param page = 1
    When method get
    Then status 200
    And match response.data == '#[]'
    And match each response.data contains { id: '#number', email: '#string' }

  @regressao
  Scenario: Consultar usuário inexistente retorna 404
    Given path 'users', 9999
    When method get
    Then status 404

  @focus
  Scenario: Criar usuário
    Given url 'https://reqres.in/api/users'
    And request { name: 'Maria', job: 'QA' }
    When method post
    Then status 201
    * print response
