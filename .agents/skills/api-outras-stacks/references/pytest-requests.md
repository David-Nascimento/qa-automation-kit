# pytest + requests (Python) — referência

Confirme a versão do Python, as libs (requests, httpx, jsonschema, pydantic) e as convenções no perfil (seção 9).

- **Timeout sempre**: `requests` não tem timeout padrão. Centralize em uma sessão/cliente:
```python
# api/client.py
import os, requests

class ApiClient:
    def __init__(self, base_url=None, token=None, timeout=(5, 30)):
        self.base_url = base_url or os.environ["BASE_URL"]
        self.timeout = timeout
        self.session = requests.Session()
        if token:
            self.session.headers["Authorization"] = f"Bearer {token}"

    def request(self, method, path, **kw):
        kw.setdefault("timeout", self.timeout)
        return self.session.request(method, f"{self.base_url}{path}", **kw)
```
- **Fixtures** (`conftest.py`): `api` (cliente autenticado, escopo `session`), massa por teste (escopo `function`) com limpeza no `yield`. Configuração por variável de ambiente/`pytest.ini`, nunca literal.
- **Contrato**: `jsonschema.validate(resp.json(), schema)` ou modelo `pydantic` (`Usuario.model_validate(resp.json())`); schemas em arquivos reutilizados.
- **Teste**:
```python
def test_criar_usuario_com_email_ja_cadastrado_retorna_409(api, usuario_payload):
    assert api.request("POST", "/usuarios", json=usuario_payload).status_code == 201
    resp = api.request("POST", "/usuarios", json=usuario_payload)
    assert resp.status_code == 409, resp.text
    validate(resp.json(), SCHEMA_ERRO)
```
- **Parametrização** para variação de dados da mesma regra: `@pytest.mark.parametrize("campo", ["nome", "email"])`.
- **Markers** para seleção: `@pytest.mark.smoke`/`regressao` (registre em `pytest.ini`: `--strict-markers`).
- **Evite**: `print` de debug, `time.sleep`, dependência de ordem entre testes, `assert` sem mensagem quando o motivo não é óbvio.
- **Execução em CI**: `pytest -m smoke --junitxml=resultado.xml`; paralelismo com `pytest-xdist` só se a massa for isolada.
