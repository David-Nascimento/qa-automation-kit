---
name: projetar-testes
description: Projeta os testes de uma história/requisito com técnicas formais, gera matriz de rastreabilidade, casos priorizados e decisão de automação (API, mobile, web, performance ou manual)
---

Siga a skill `design-de-teste` para o requisito informado pelo usuário (texto da história, critérios de aceite, trecho de documento ou contrato/Swagger).

1. Leia `.agents/project-profile.md` (seções 3, 7 e 12).
   - **Com o agentes-qa-hub** (seção 12 preenchida): se existir `<pasta dos agentes>/saida/<STORY>/story.json`, ele é o requisito. Use os critérios do arquivo, nunca a memória; critério com `"nota": "vago"` vira **pergunta** (com a `sugestao` do arquivo como ponto de partida), e `atencao` vira `ASSUMIDO` explícito. Não existe? Peça para rodar `npm run atena -- avaliar <STORY>` na pasta dos agentes.
2. Extraia as regras (`R#`) e **liste as ambiguidades como perguntas**. Se alguma pergunta bloquear o design de um caso P1, pare e pergunte ao usuário; as demais viram `ASSUMIDO` no documento.
3. Escolha e aplique as técnicas (consulte `.agents/skills/design-de-teste/references/tecnicas.md`), os checklists de plataforma e a priorização por risco.
4. Salve o documento no formato padrão da skill no local definido pelo perfil (padrão: `docs/design-de-teste/<slug>.md`).
5. Verifique o checklist de qualidade do design e reporte: nº de regras, nº de casos por nível (API / Mobile / Web / Performance / Manual), nº de perguntas abertas.
6. Pergunte se deve seguir para a escrita: `/nova-feature` (mobile), `/novo-teste-api` (API), `/novo-teste-web` (web) e `/novo-teste-performance` (carga), usando a seção "Cenários a automatizar" do documento.

Não escreva `.feature` neste comando.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:8c21134ca0 -->
