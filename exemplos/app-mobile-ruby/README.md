# app-mobile-ruby — projeto de exemplo (mobile)

Mini scaffold **Ruby + Appium + Cucumber (Gherkin em pt-BR)**, com page objects, steps e hooks. Serve para testar as skills de mobile do kit.
Não executa de verdade (não há dispositivo); o que importa é a **análise estática** e a **geração/revisão** feita pela IA.

## Defeitos plantados (o gate/revisor deve achar)
| # | Onde | Problema | Regra |
|---|---|---|---|
| 1 | `features/login.feature` | cenário com `@wip` | tags proibidas |
| 2 | `features/step_definitions/login_steps.rb` | `sleep 3` no step | sleep em steps |
| 3 | `features/step_definitions/login_steps.rb` | `find_element` direto no step | driver nos steps |

Todo o resto segue o padrão (pages com locators `accessibility_id`, espera na `BasePage`, senha por variável de ambiente).
