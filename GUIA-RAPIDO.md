# Guia rápido: recomendações e uso no dia a dia

Uma página. Os detalhes, exemplos de saída e solução de problemas estão no [README](README.md).

## 1. Regras de ouro

1. **Rode `/mapear-projeto` uma vez** em cada repositório, antes de tudo, e revise o `.agents/project-profile.md`. O perfil vence qualquer exemplo das skills.
2. **Rode o gate antes de commitar**, sempre. É um pré-check rápido, não substitui o Sonar/CI.
3. **Gere a baseline uma vez** em projeto antigo (`--baseline`), para só os problemas novos reprovarem. Commite o arquivo.
4. **Nunca afrouxe uma regra só para passar.** Corrija o código ou justifique no PR.
5. **A IA propõe, você decide.** Ela não faz commit, push nem baseline sem você pedir.
6. **Segredo que apareceu no gate: rotacione.** Tirar do código não basta se já foi commitado.
7. **Declare só as stacks que o repositório tem.** Seção do perfil como `nenhum` faz a skill parar em vez de inventar.

## 2. Setup (uma vez por repositório)

```bash
# 1. copie AGENTS.md, GEMINI.md, .agents/ e .gemini/ para a raiz do repositório
# 2. no Gemini CLI / Antigravity:
/mapear-projeto
# 3. confira o perfil e o quality-gate.conf; depois:
bash .agents/skills/static-quality-gate/scripts/quality_gate.sh --baseline   # só em projeto com dívida antiga
```

## 3. Dia a dia: o que usar em cada situação

| Situação | Faça |
|---|---|
| Chegou uma história nova | `/projetar-testes <história>` e depois o comando da camada decidida (tabela abaixo) |
| Escrever teste | `/nova-feature` (mobile), `/novo-teste-api`, `/novo-teste-web`, `/novo-teste-performance` |
| Vai abrir o PR | Gate, depois `/revisar`; se reprovar, `/corrigir` |
| Quer saber se falta teste | `/revisar-cobertura <história ou design>` |
| Precisa entregar a documentação dos testes | `/documentar-features` |
| A estrutura do projeto mudou | `/mapear-projeto` de novo e revise o perfil |
| Usa o agentes-qa-hub (opcional) | Preencha a seção 12 do perfil; o `/projetar-testes` lê o `story.json` e os comandos de escrita põem a tag do caso do `casos.json` ([guia](docs/INTEGRACAO-AGENTES.md)) |

| Camada | Comando | Quando escolher |
|---|---|---|
| Mobile | `/nova-feature` | Fluxo do usuário no app |
| API | `/novo-teste-api` | Regra de negócio, contrato, erros. É a mais barata e estável |
| Web | `/novo-teste-web` | Fluxo no navegador que só a UI valida |
| Performance | `/novo-teste-performance` | Existe requisito de carga/SLO. **Nunca invente SLO nem rode carga em produção sem autorização** |

Regra prática: teste na **camada mais baixa que prova o comportamento**. O `/projetar-testes` já faz essa decisão; siga-a.

## 4. Rotina enxuta

```
História → /projetar-testes → /nova-feature | /novo-teste-* → gate → /revisar → (/corrigir) → PR
```

- Comece sempre pelo `/projetar-testes`; testar sem design gera teste na camada errada.
- Peça em linguagem natural quando quiser só um papel: *"revisor-gherkin neste .feature"*, *"rode o static-quality-gate"*.
- Passe contexto no comando: `/novo-teste-api POST /pedidos` rende mais que o comando sozinho.

## 5. O que o gate faz (e o que não faz)

**Faz:** Gherkin e Page Objects no padrão, regras de Karate/Web/API/Performance por texto, segredos (valor nunca exibido) e, se instalados, `gitleaks`, `npm audit`, `pip-audit` e `bundle-audit`.

**Não faz:** substituir Sonar, SAST, linter da stack, compilação ou o CI. O que não está instalado aparece como "pulado/não verificado". Leia essa linha.

Ajustes comuns no `.agents/quality-gate.conf`:

| Quero | Mexa em |
|---|---|
| Bloquear senha literal | `SECRETS_POLICY="block"` |
| Bloquear vulnerabilidade de dependência | `AUDIT_POLICY="block"` |
| Desligar a parte de segurança (o CI já cobre) | `SECURITY_TOOLS="off"` |
| Apontar a pasta dos testes web/API/performance | `WEB_ROOT`, `API_ALT_ROOT`, `PERF_ROOT` (+ `*_DIRS`) |

## 6. Erros comuns

| Erro | Correção |
|---|---|
| Pular o `/mapear-projeto` | A IA usa exemplos genéricos. Rode e revise o perfil |
| Gate reprova tudo no projeto antigo | Gere a baseline (`--baseline`) e commite |
| Aceitar o código da IA sem rodar | Rode o teste e o gate; os exemplos das stacks novas vêm de memória e devem ser conferidos com a versão da sua ferramenta |
| Usar `sleep`/espera fixa, `.only`, URL ou senha no teste | O gate acusa; corrija em vez de baselinar |
| Comando sem contexto | Informe a história, o endpoint ou o arquivo |

## 7. Antes de cada PR (checklist)

- [ ] Gate `✅ APROVADO` e nenhuma linha de segurança "não verificada" que o CI não cubra
- [ ] `/revisar` sem bloqueadores
- [ ] Nenhum segredo, nenhuma regra desligada, nenhuma baseline nova sem justificativa
- [ ] Testes novos rodaram de verdade (não só passaram no gate)

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:ac7e3d8244 -->
