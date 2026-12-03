---
name: documentar-features
description: Lê todas as features do projeto (.feature Cucumber mobile e Karate) e gera o relatório de casos de teste em Markdown, um bloco por caso com Objetivo, Pré-Condições, tabela de Passos (Ação / Resultado Esperado), Resultados Esperados e Critérios de Aceitação, mais resumo e índice. Use quando pedirem documentação dos testes, relatório de casos, "gerar os CTs", inventário ou evidência de cobertura a partir das features.
---

> **Antes de usar esta skill, leia `.agents/project-profile.md`** (seções 2, 3, 4 e 7). Os caminhos das features vêm do `.agents/quality-gate.conf`; o padrão de ID dos casos e o local do relatório, do perfil.

# Documentar features (relatório de casos de teste)

Transforma o que está **escrito nas features** em documentação de casos de teste. O relatório é **gerado**: a fonte da verdade continua sendo o `.feature`.

## Como funciona (duas partes)
1. **Script (determinístico)** — `scripts/gerar_relatorio.rb` lê todas as features e monta a estrutura inteira, sem inventar nada. Só precisa de Ruby (já existe no projeto mobile), sem gems, e roda igual em Windows/Linux/macOS. Consome zero contexto do assistente, mesmo com centenas de cenários.
2. **Enriquecimento (assistido, opcional)** — o assistente escreve o **Objetivo** e os **Critérios de Aceitação** em linguagem de negócio, usando **apenas** o conteúdo das features, e grava em `enriquecimento.json`. Sem isso o relatório sai completo, com Objetivo e Critérios automáticos.

## Fluxo

### 1. Gerar
Na raiz do repositório:
```bash
ruby .agents/skills/documentar-features/scripts/gerar_relatorio.rb
```
Saída padrão: `docs/relatorio-testes/relatorio-features.md` (ajuste com `--saida`; use o local do perfil, seção 7).
Opções: `--tipo mobile|api|web|todos` (`api` inclui Karate e outras stacks de API) · `--titulo "Relatório ..."` · `--id-tag 'REGEX'` (tag que já traz o ID do caso, sem `@`; padrão `CT[-_]?\d+`) · `--prefixo TXT` (ID sequencial quando não há tag; padrão `CT`) · `--raiz DIR`.

### 2. Conferir
Leia o **Resumo** no topo do relatório: nº de features, casos, mobile/API, esquemas com variações, ignorados. Se os números não batem com o esperado, confira `RUBY_ROOT`, `FEATURES_DIRS`, `KARATE_ROOT` e `KARATE_FEATURES_DIRS` no `quality-gate.conf`.

### 3. Enriquecer (recomendado para entrega)
```bash
ruby .agents/skills/documentar-features/scripts/gerar_relatorio.rb --pendentes
```
Imprime um JSON com os casos ainda sem enriquecimento, cada um com `_contexto` (pré-condições e passos resumidos). Preencha `objetivo` e `criterios` e **mescle** em `docs/relatorio-testes/enriquecimento.json` (mesma pasta do relatório). Em projetos grandes, faça por feature, em lotes de ~20 casos, e gere de novo a cada lote.

Formato (a chave é `caminho-da-feature::título do cenário`):
```json
{
  "mobile/features/pedido/tipo_pedido.feature::Selecionar tipo de pedido \"Para comer aqui\"": {
    "objetivo": "Validar que, ao escolher \"Para comer aqui\", o pedido é registrado como consumo no local e o cardápio é exibido.",
    "criterios": [
      "O tipo de pedido fica registrado como \"dine-in\".",
      "O cardápio é exibido após a escolha."
    ]
  }
}
```

**Regras do enriquecimento (inegociáveis):**
- **Objetivo**: uma frase começando por "Validar que...", dizendo *o quê* e *por quê* para o negócio, a partir do título e dos passos.
- **Critérios de Aceitação**: 2 a 5 itens verificáveis, **cada um rastreável** a um passo `Então`, a uma linha de Exemplos ou a uma tag.
- **Nunca invente** número, tempo de resposta, mensagem, comportamento ou requisito que não esteja na feature (ex.: "carrega em menos de 3 segundos" só se estiver escrito). Faltou informação → não escreva o critério; deixe o automático.
- Não altere nenhum `.feature`. Se encontrar cenário ruim ou ambíguo, registre como observação ao usuário.
- Linguagem do negócio; sem ids de elemento, xpath ou detalhes técnicos (em API, o endpoint e o status podem aparecer).

### 4. Gerar de novo e entregar
Rode o passo 1 outra vez (o `enriquecimento.json` é aplicado sozinho). Responda com: caminho do relatório, números do resumo, quantos casos foram enriquecidos e avisos (entradas obsoletas no JSON, cenários sem `Então`, IDs sequenciais).

## Mapeamento Gherkin → relatório
| Relatório | Origem |
|---|---|
| `CTxxx - título` | Cenário / Esquema do Cenário. O ID vem da tag (`@CT123`) ou é sequencial (`CT001`...) |
| Tipo, Tags, Origem | Local da feature (Mobile/API), tags herdadas + do cenário, `arquivo:linha` |
| Pré-Condições | `Contexto` + passos `Dado` (API: `* def`/`callonce` antes da 1ª chamada) |
| Passos → Ação | Cada `Quando`/`E` de ação (API: a chamada, ex.: ``Enviar `POST /usuarios` ``, com headers, parâmetros e corpo) |
| Passos → Resultado Esperado | Os `Então`/`E` que seguem a ação (API: `status` e `match`) |
| Resultados Esperados | Todos os `Então` do cenário, sem repetição |
| Massa de Dados | Tabelas de `Exemplos` (vários blocos são unidos); tabelas dentro de passos viram "— dados: ..." |
| Objetivo / Critérios | `enriquecimento.json`; sem ele, texto automático seguro |

Cenários e features com `@ignore` não entram (são contados no resumo). A pasta `.agents/` e pastas de build (`target`, `node_modules`...) são ignoradas.

## Limitações a ter em mente
- O script lê só arquivos `.feature`, das raízes do `quality-gate.conf`: mobile (`RUBY_ROOT`/`FEATURES_DIRS`), Karate (`KARATE_ROOT`), web (`WEB_ROOT`/`WEB_TESTS_DIRS`) e API em outras stacks (`API_ALT_ROOT`/`API_ALT_DIRS`). Se o mesmo arquivo cair em mais de uma raiz, vale a ordem Karate > web > API outra stack > mobile.
- Testes **sem Gherkin** (specs Playwright/Cypress/Selenium, pytest, REST Assured sem Cucumber, coleções Postman, scripts k6/JMeter) **não entram** no relatório. Web e API em outras stacks usam a tradução declarativa (como o mobile): passos `Dado`/`Quando`/`Então` viram Pré-Condições, Ação e Resultado Esperado.
- O script lê Gherkin em português e inglês; não valida a sintaxe (use o quality gate / `cucumber --dry-run` para isso).
- **IDs sequenciais mudam** quando se insere um cenário antes de outro. Para IDs estáveis (rastreabilidade, Xray/Zephyr), coloque a tag de ID no cenário e use `--id-tag`.
- O enriquecimento é ligado ao título do cenário: renomear o cenário gera aviso de entrada obsoleta no relatório.
- Em API, a tradução de passos Karate é resumida (chamada, status e validações); passos complexos aparecem como código.
- Sem Ruby disponível: siga a tabela de mapeamento acima e monte o relatório manualmente, por feature, no mesmo formato.

## Formato de referência
Veja `exemplo/relatorio-exemplo.md` nesta pasta.

## Checklist
- [ ] Números do resumo conferem com as features do projeto.
- [ ] Nenhum Objetivo/Critério enriquecido traz informação que não está na feature.
- [ ] Sem avisos de entradas obsoletas no `enriquecimento.json`.
- [ ] IDs estáveis (tag) quando o time precisa rastrear casos.
- [ ] Relatório gerado de novo após qualquer mudança nas features.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:a24e6c6b49 -->
