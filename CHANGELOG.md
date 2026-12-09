# Changelog

Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/); versionamento [SemVer](https://semver.org/lang/pt-BR/).

## [Não lançado]

## [1.4.0] - 2026-12-08
### Adicionado
- Integração opcional com o **agentes-qa-hub** (seção 12 do perfil e `.agents/integracao-agentes.md`, que vai junto na instalação; versão com diagrama em `docs/INTEGRACAO-AGENTES.md`): o kit lê os arquivos que os agentes gravam em `saida/<STORY>/`, sem chamar Jira nem Jenkins.
- `/projetar-testes` usa o `story.json` dos agentes como requisito: critério vago vira pergunta, critério com atenção vira `ASSUMIDO`.
- `/novo-teste-api`, `/novo-teste-web` e `/nova-feature` usam o `casos.json`: tag do caso no Zephyr (`@PROJ-T12`) e título começando pela chave, para o resultado do Jenkins voltar ao caso certo. Chave simulada (`DRY_RUN`) nunca é usada.
- `/revisar-cobertura` marca cenários instáveis e lentos a partir do monitoramento do Argos (`saida/argos/estado.json`).

## [1.3.0] - 2026-12-03
### Alterado
- `quality-gate.conf` nasce **neutro**: nenhuma stack ativa por padrão (antes o mobile/Ruby vinha ligado). Blocos por stack; o `/mapear-projeto` agora **reescreve o conf só com as stacks mapeadas** e apaga as demais.
- `quality_gate.sh`: `RUBY_ROOT` vazio por padrão; imprime `Stacks ativas: ...` e avisa quando não há conf.
- `AGENTS.md`: depois do mapeamento, tudo parte da estrutura mapeada (seção `nenhum` = não aplicar). Regra de comando para Gemini (`/nome`) e Codex (`@nome`).
- Perfil: seções 2, 3 e 4 também valem `nenhum` quando a stack não existe.
- Exemplos: confs enxutos, com `# Stacks mapeadas`.

## [1.2.0] - 2026-12-03
### Adicionado
- 5 projetos de exemplo com defeitos plantados (`app-mobile-ruby`, `api-karate`, `web-playwright`, `api-pytest`, `perf-k6`) e `exemplos/ROTEIRO-DE-TESTE.md`.
- CI roda o gate em todos os exemplos.

## [1.1.1] - 2026-12-03
### Corrigido
- Referência quebrada em `projetar-testes` (caminho de `tecnicas.md`).
### Alterado
- Termos internos ("empresa") generalizados para "equipe" nas skills e na documentação.
### Adicionado
- `.gitignore`.

## [1.1.0] - 2026-12-03
### Alterado
- Licença passa de MIT para **proprietária** (veja `LICENSE`). Versões 1.0.0 e anteriores seguem sob MIT para quem já as obteve.
### Adicionado
- Identificadores de autoria (marca d'água) nos arquivos de conteúdo para rastrear cópias.

## [1.0.0] - 2026-12-03
### Adicionado
- 27 skills em `.agents/skills/` (10 de conhecimento, 8 `revisor-*`, 9 só-comando).
- 10 comandos Gemini em `.gemini/commands/`.
- `AGENTS.md` como fonte única; `GEMINI.md` importa via `@AGENTS.md`.
- `quality_gate.sh` (mobile, Karate, web, API, performance, segredos) e `gerar_relatorio.rb`.
- Documentação: `README.md`, `GUIA-RAPIDO.md`, `docs/EXEMPLOS.md`, `docs/ESTRUTURA.md` com diagramas.
- `LICENSE` (MIT, substituída na 1.1.0), `CONTRIBUTING.md`, `SECURITY.md`, templates de issue/PR.
- `exemplos/projeto-bom` e `exemplos/projeto-ruim` para testar o gate.
- CI do próprio kit (`.github/workflows/ci.yml`).
