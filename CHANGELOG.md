# Changelog

Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/); versionamento [SemVer](https://semver.org/lang/pt-BR/).

## [Não lançado]

## [1.0.0] - 2026-12-03
### Adicionado
- 27 skills em `.agents/skills/` (10 de conhecimento, 8 `revisor-*`, 9 só-comando).
- 10 comandos Gemini em `.gemini/commands/`.
- `AGENTS.md` como fonte única; `GEMINI.md` importa via `@AGENTS.md`.
- `quality_gate.sh` (mobile, Karate, web, API, performance, segredos) e `gerar_relatorio.rb`.
- Documentação: `README.md`, `GUIA-RAPIDO.md`, `docs/EXEMPLOS.md`, `docs/ESTRUTURA.md` com diagramas.
- `LICENSE` (MIT), `CONTRIBUTING.md`, `SECURITY.md`, templates de issue/PR.
- `exemplos/projeto-bom` e `exemplos/projeto-ruim` para testar o gate.
- CI do próprio kit (`.github/workflows/ci.yml`).
