import os
import pytest
import requests


@pytest.fixture(scope="session")
def base_url():
    return os.environ.get("BASE_URL", "https://jsonplaceholder.typicode.com")


@pytest.fixture
def api(base_url):
    sessao = requests.Session()
    sessao.headers.update({"Accept": "application/json"})
    sessao.base_url = base_url
    return sessao
