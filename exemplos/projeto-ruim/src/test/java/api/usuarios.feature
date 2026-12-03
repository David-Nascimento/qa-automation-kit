@wip
Feature: Usuários

  Scenario: Listar usuários
    Given url 'https://api.meu-sistema.com'
    And path 'users'
    When method get
    Then status 200
