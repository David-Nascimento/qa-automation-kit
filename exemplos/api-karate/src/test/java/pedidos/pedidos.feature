@api @pedidos
Feature: Pedidos

  Scenario: Listar pedidos
    Given url baseUrl
    And path 'orders'
    When method get
    Then status 200
