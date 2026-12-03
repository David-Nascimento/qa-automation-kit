# perf-k6 — projeto de exemplo (performance)

Dois scripts **k6**: `smoke.js` (correto) e `carga.js` (com defeitos). Serve para testar `/novo-teste-performance`, `testes-de-performance` e `revisor-performance`.

## Defeitos plantados em `carga.js`
| # | Problema | Regra |
|---|---|---|
| 1 | URL fixa `https://test-api.k6.io` | URL hardcoded (use `__ENV`) |
| 2 | `console.log` dentro da iteração | degrada o gerador de carga (aviso) |
| 3 | sem `thresholds` | script sem critério de aprovação |
