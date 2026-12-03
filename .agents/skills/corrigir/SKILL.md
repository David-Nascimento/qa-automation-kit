---
name: corrigir
description: Corrige os bloqueadores do quality gate e roda de novo até passar
---

1. Rode `bash .agents/skills/static-quality-gate/scripts/quality_gate.sh`. Escopo: o caminho informado pelo usuário ou, sem argumento, os arquivos alterados no git. Não corrija dívida legada coberta pela baseline sem pedido explícito.
2. Corrija cada bloqueador seguindo as skills `gherkin-bdd`, `appium-page-objects` e `karate-api` e o perfil do projeto.
3. **Nunca** faça o gate passar mudando as regras: não desabilite cop do RuboCop nem regra do gherkin-lint, não edite `.rubocop*.yml`, `.gherkin-lintrc` ou `.agents/quality-gate.conf`, e **não rode `--baseline`** (isso esconde o problema em vez de corrigi-lo).
4. Se a correção exigir decisão de negócio (por exemplo, o resultado esperado de um cenário sem `Então`), pare e pergunte.
5. Rode o gate de novo. Repita no máximo **3 vezes**; se ainda restarem bloqueadores, pare e reporte quais sobraram e por quê.
6. Mostre o diff resumido (`git diff --stat` e as mudanças relevantes; sem git, liste os arquivos alterados) e o resultado final do gate.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:b6a016df2d -->
