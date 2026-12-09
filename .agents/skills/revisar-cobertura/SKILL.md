---
name: revisar-cobertura
description: Compara os testes existentes (mobile, API, web e performance) com um requisito ou design de teste e aponta lacunas, redundâncias e testes na camada errada
---

Analise a cobertura do requisito ou do documento de design informado pelo usuário.

1. Leia `.agents/project-profile.md` e o requisito/design indicado (se só houver o requisito, extraia as regras `R#` conforme a skill `design-de-teste`).
2. Localize os testes relacionados nas pastas de testes do perfil (features mobile, Karate, web, API e performance) (busque por termos da regra, tags de card/ID e títulos de cenário).
3. Monte a matriz **Regra → testes existentes** (arquivo:linha do cenário).
4. Classifique e reporte:
   - **Lacunas**: regras sem teste; limites/negativos/estados inválidos faltando.
   - **Redundâncias**: mesma regra validada na UI e na API sem necessidade; cenários equivalentes.
   - **Camada errada**: regra de negócio testada só na UI; jornada simples em excesso na UI.
   - **Fracos**: cenários sem resultado verificável ou com dados que não exercitam o limite.
   - **Com o agentes-qa-hub** (perfil, seção 12): se existir `<pasta dos agentes>/saida/argos/estado.json`, marque também os cenários **instáveis** (`"instavel": true`) e os **lentos** (último tempo bem acima da média do histórico) entre os testes encontrados, como pontos de atenção.
5. Proponha os casos novos no formato de tabela da skill (ID, regra, técnica, condição, resultado, prioridade, nível). **Não altere arquivos.**

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:f06151b4b3 -->
