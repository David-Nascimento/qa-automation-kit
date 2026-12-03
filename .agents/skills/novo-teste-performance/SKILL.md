---
name: novo-teste-performance
description: Cria script de performance (k6 ou JMeter) para um cenário de carga, com thresholds, parametrização e massa
---

Leia `.agents/project-profile.md` (seção 10) e `.agents/quality-gate.conf`. Se o repositório não tem testes de performance (seção 10 `nenhum`/vazia ou `PERF_ROOT` vazio), diga isso e **pare**.

1. Siga a skill `testes-de-performance`, seção 1: levante objetivo, perfil de carga, SLOs, ambiente e massa. **Não invente metas**: o que o usuário não informou vira pergunta ou `ASSUMIDO`, e perguntas que mudam o resultado (SLO, volume, ambiente permitido) são feitas antes de gerar o script.
2. Siga a skill `revisor-performance` para criar o script na ferramenta e nas convenções do perfil, com fases, think time, checks, thresholds/assertions e tudo parametrizado.
3. Entregue também o comando de execução (CLI, sem GUI), a massa necessária e onde o resultado é gravado.
4. Rode a skill `static-quality-gate` e informe o resultado.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:275f1eae63 -->
