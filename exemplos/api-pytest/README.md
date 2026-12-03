# api-pytest — projeto de exemplo (API fora do Karate)

Mini projeto **pytest + requests** com fixtures de sessão e `BASE_URL` por variável. Serve para testar `api-outras-stacks`, `revisor-api-outras-stacks` e `/novo-teste-api` (escolhendo a stack pelo perfil).

## Defeitos plantados
| # | Onde | Problema | Regra |
|---|---|---|---|
| 1 | `tests/test_posts.py` | URL `https://jsonplaceholder...` fixa em `test_cria_post` | URL hardcoded |
| 2 | `tests/test_posts.py` | `time.sleep(2)` | espera fixa |
| 3 | `tests/test_posts.py` | `requests.post` sem `timeout` e sem usar a fixture | revisão da IA |
