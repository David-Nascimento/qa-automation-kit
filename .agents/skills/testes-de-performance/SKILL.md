---
name: testes-de-performance
description: Padrão de testes de performance (carga, estresse, pico, resistência) com k6 e JMeter: modelagem de carga, critérios de aprovação (SLO/thresholds), massa, parametrização por ambiente e execução em CI. Use ao projetar ou revisar scripts de performance.
---

> **Antes de usar esta skill, leia `.agents/project-profile.md`** (seção 10 — Performance). Ferramenta, caminhos, ambientes permitidos e metas da empresa vêm de lá e **vencem** os exemplos.

> **Guarda:** se a seção 10 do perfil estiver `nenhum`/vazia ou `PERF_ROOT` vazio no `quality-gate.conf`, não há testes de performance: informe e **pare**.

# Padrão de testes de performance (k6 · JMeter)

Detalhes por ferramenta em `references/` (leia só a do projeto): `references/k6.md` · `references/jmeter.md`.

## 1. Antes de escrever script: modelar a carga
Perguntas obrigatórias (sem resposta, registre `ASSUMIDO` e peça confirmação — **nunca invente metas**):
1. **Objetivo**: carga esperada (validar SLO), estresse (achar o limite), pico (spike), resistência/soak (vazamento) ou capacidade?
2. **Perfil real**: usuários/requisições por segundo no pico, distribuição entre endpoints/jornadas, tempo de reflexão (*think time*), origem (produção/analytics).
3. **Critérios de aprovação (SLO)**: latência p95/p99 por endpoint, taxa de erro máxima, vazão mínima, uso de recursos se monitorado.
4. **Ambiente**: qual é permitido (nunca produção sem autorização explícita do dono do ambiente), com massa e capacidade comparáveis?
5. **Massa**: dados suficientes e únicos (usuários, tokens, ids) para o volume; evitar cache artificial por repetição de dados.
O design pode seguir a skill `design-de-teste` (regras = SLOs; casos = cenários de carga; prioridade por risco).

## 2. Princípios
1. **Todo teste tem critério automático de aprovação**: *thresholds* (k6) ou assertions/limites (JMeter). Sem critério, vira só um gráfico.
2. **Modelo de carga aberto para vazão** (taxa de chegada constante) e **fechado para usuários simultâneos**: escolha conscientemente (k6: executors `constant-arrival-rate`/`ramping-arrival-rate` x `constant-vus`/`ramping-vus`).
3. **Fases**: aquecimento (*ramp-up*) → patamar estável → *ramp-down*. Meça no patamar, não no aquecimento.
4. **Think time realista** entre ações; sem ele a carga não representa usuários.
5. **Validar a resposta**, não só o tempo: `check` (k6)/assertion (JMeter) em status e conteúdo mínimo; resposta rápida de erro 500 não é sucesso.
6. **Sem hardcode**: URL, tokens e volumes por variável de ambiente/parâmetro (`__ENV` no k6, `-J`/`__P()` no JMeter).
7. **Massa parametrizada** (CSV/JSON compartilhado entre VUs/threads), sem dados únicos reutilizados quando a regra exige unicidade.
8. **Autenticação fora do laço quente**: obter token no `setup`/antes do teste quando possível, não a cada iteração (salvo se for o objeto do teste).
9. **Execução sem interface**: modo CLI/headless; GUI só para montar/depurar o script.
10. **Resultados versionados e comparáveis**: guarde resumo (JSON/HTML) por execução, com versão do sistema, ambiente e parâmetros, para comparar tendência.
11. **Cuidado com o gerador**: monitore CPU/rede da máquina de carga; se ela satura, o resultado é inválido.

## 3. Checklist rápido
- [ ] Objetivo, perfil de carga, SLOs e ambiente registrados (ou `ASSUMIDO` explícito).
- [ ] Thresholds/assertions por endpoint e por erro.
- [ ] Fases de ramp-up/patamar/ramp-down; think time.
- [ ] Checks de status e conteúdo.
- [ ] URL, credenciais e volume parametrizados; sem segredo no script.
- [ ] Massa suficiente e parametrizada.
- [ ] Execução em CLI; resultado exportado.
- [ ] Ambiente autorizado (não produção).

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:29defb9165 -->
