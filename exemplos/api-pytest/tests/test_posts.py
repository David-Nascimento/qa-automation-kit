import time
import requests


def test_lista_posts(api):
    r = api.get(f"{api.base_url}/posts", timeout=10)
    assert r.status_code == 200
    assert isinstance(r.json(), list)


def test_post_inexistente_retorna_404(api):
    r = api.get(f"{api.base_url}/posts/99999", timeout=10)
    assert r.status_code == 404


def test_cria_post():
    r = requests.post("https://jsonplaceholder.typicode.com/posts", json={"title": "x", "body": "y", "userId": 1})
    time.sleep(2)
    assert r.status_code == 201
