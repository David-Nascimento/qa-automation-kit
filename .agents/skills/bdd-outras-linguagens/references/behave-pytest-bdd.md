# Behave e pytest-bdd (Python) — referência

## Behave
- **Estrutura**: `features/*.feature`, `features/steps/*.py`, `features/environment.py` (hooks), `behave.ini`/`setup.cfg` (config).
- **Contexto**: o objeto `context` vive durante o cenário/feature; guarde Page Objects/clients nele, não em globais de módulo.
```python
from behave import given, when, then

@given('que o cliente está na tela de login')
def step_impl(context):
    context.login = LoginPage(context.driver)

@when('ele faz login com credenciais válidas')
def step_impl(context):
    u = Massa.usuario("valido"); context.login.fazer_login(u["email"], u["senha"])

@then('ele deve ver a mensagem "{msg}"')
def step_impl(context, msg):
    assert context.login.mensagem_de_erro() == msg
```
- **Hooks** (`environment.py`): `before_all`, `before_scenario`, `after_scenario(context, scenario)`; screenshot/log na falha dentro de `after_step`/`after_scenario` quando `scenario.status == "failed"`; fechar driver sempre.
- **Dry-run**: `behave --dry-run` (steps indefinidos aparecem como *undefined* com snippets); exclua `@wip` com `behave --tags=~@wip` (ou `-t "not @wip"` nas versões novas — confira a versão do projeto).

## pytest-bdd
- **Estrutura**: `.feature` + módulo `test_*.py` que liga os cenários (`scenarios("features/login.feature")`); steps em `conftest.py`/`steps/`.
- **Contexto**: fixtures (`@pytest.fixture`) — escopo `function` para o que muda por cenário; injete fixtures nos steps; estado compartilhado de um cenário via fixture tipo `dict`/dataclass, nunca global.
```python
from pytest_bdd import given, when, then, parsers, scenarios
scenarios("features/login.feature")

@given("que o cliente está na tela de login", target_fixture="login")
def _(driver): return LoginPage(driver)

@when("ele faz login com credenciais válidas")
def _(login): u = Massa.usuario("valido"); login.fazer_login(u["email"], u["senha"])

@then(parsers.parse('ele deve ver a mensagem "{msg}"'))
def _(login, msg): assert login.mensagem_de_erro() == msg
```
- **Dry-run/gate**: `pytest --collect-only` falha em step ausente ao coletar cenários; marcadores (`@smoke`) viram `pytest -m smoke` (registre em `pytest.ini` com `--strict-markers`).
- **Evite** em ambos: `time.sleep`, `print` de debug, `import *` de steps, regex ambígua, estado em variável global.
