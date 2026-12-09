---
name: novo-teste-api
description: Cria testes de API para um endpoint na stack do projeto (Karate, REST Assured, Postman/Newman ou pytest + requests), com schema e massa
---

Leia `.agents/project-profile.md` (seções 4 e 9) e `.agents/quality-gate.conf` e identifique a stack de API do projeto:
- **Karate** (seção 4 preenchida e `KARATE_ROOT` definido): siga a skill `revisor-karate-api` e a `karate-api`.
- **Outra stack** (seção 9 preenchida e `API_ALT_ROOT` definido: REST Assured, Postman/Newman, pytest + requests): siga a skill `revisor-api-outras-stacks` e a `api-outras-stacks`.
- **Nenhuma**: diga isso e **pare**. Se houver as duas, pergunte em qual criar (ou siga o que o usuário indicou).

Gere happy path, negativos principais (400/401/404/409/422 aplicáveis), schema/modelo e massa nos locais e padrões do perfil. Se existir design de teste, parta dos casos `API` + `Automatizar = Sim`.
**Com o agentes-qa-hub** (perfil, seção 12): leia `<pasta dos agentes>/saida/<STORY>/casos.json`. Para cada cenário automatizado que corresponde a um caso, use a `tag` do arquivo (ex.: `@PROJ-T12`) e comece o título pela `chave` (ex.: `PROJ-T12 Login com sucesso`): é assim que o Zeus casa o resultado do Jenkins com o caso. Só use casos com `"simulado": false`; sem chave, **não invente**: deixe o cenário sem tag de caso e avise.
Ao final, rode a skill `static-quality-gate`.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:537dc955b1 -->
