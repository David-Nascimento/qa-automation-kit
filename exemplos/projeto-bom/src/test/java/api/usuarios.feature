@smoke @api
Feature: Usuários

  Scenario: Listar usuários
    Given url baseUrl
    And path 'users'
    When method get
    Then status 200
