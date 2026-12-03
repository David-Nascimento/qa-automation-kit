# Exemplos — testando o quality gate

Dois mini-projetos para ver o gate aprovando e reprovando. Rodam sem instalar nada (só `bash`).

```bash
# Projeto bom → ✅ APROVADO (exit 0)
cd exemplos/projeto-bom
QG_CONF="$PWD/quality-gate.conf" bash ../../.agents/skills/static-quality-gate/scripts/quality_gate.sh

# Projeto ruim → ❌ REPROVADO (exit 1)
cd ../projeto-ruim
QG_CONF="$PWD/quality-gate.conf" bash ../../.agents/skills/static-quality-gate/scripts/quality_gate.sh
```

O `projeto-ruim` contém de propósito: `@wip`, URL fixa, `waitForTimeout`, `test.only`, `page.pause()`,
token fake no formato do GitHub, k6 sem thresholds. **Os valores são falsos** — não são credenciais reais.

O CI do kit roda os dois e exige: bom = exit 0, ruim = exit ≠ 0.

## Mais exemplos (para testar as skills com IA)

Além do par bom/ruim, há cinco projetos por stack, cada um com defeitos plantados: `app-mobile-ruby`, `api-karate`, `web-playwright`, `api-pytest` e `perf-k6`.
O passo a passo, com os comandos e o resultado esperado, está em [ROTEIRO-DE-TESTE.md](ROTEIRO-DE-TESTE.md).
