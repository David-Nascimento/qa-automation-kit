# api-karate — projeto de exemplo (API Karate)

Mini projeto **Maven + Karate 1.4** com `karate-config.js`, runner JUnit 5 e features. Serve para testar `/novo-teste-api`, `karate-api` e `revisor-karate-api`.

## Defeitos plantados
| # | Onde | Problema | Regra |
|---|---|---|---|
| 1 | `usuarios.feature` | `@focus` no cenário "Criar usuário" | tags proibidas |
| 2 | `usuarios.feature` | `Given url 'https://reqres.in/...'` fixo | URL hardcoded |
| 3 | `usuarios.feature` | `* print response` | print esquecido (aviso) |
| 4 | `pedidos.feature` | cenário **sem verificação** além do status; sem asserts de corpo | cenário fraco (revisão da IA) |

`/novo-teste-api` deve gerar features seguindo o `karate-config.js` (`baseUrl`) e o padrão de tags do projeto.
