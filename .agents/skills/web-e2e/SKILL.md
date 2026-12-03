---
name: web-e2e
description: Padrão de testes web end-to-end com Page Objects para Playwright, Cypress e Selenium (TypeScript, JavaScript, Java ou Python). Use ao criar ou revisar specs, pages, fixtures e configuração de testes web, ou ao investigar testes web instáveis (flaky).
---

> **Antes de usar esta skill, leia `.agents/project-profile.md`** (seção 8 — Web E2E). Ferramenta, linguagem, caminhos, convenções e regras da empresa vêm de lá e **vencem** os exemplos abaixo. Os **princípios** valem sempre; os exemplos de código são ilustrativos.

> **Guarda:** se a seção 8 do perfil estiver `nenhum`/vazia ou `WEB_ROOT` vazio no `quality-gate.conf`, o repositório **não tem testes web**: informe isso e **pare** (não crie estrutura web sem pedido).

# Padrão Web E2E

Detalhes por ferramenta ficam em `references/` (leia **só** a da ferramenta do projeto, definida pelo perfil):
`references/playwright.md` · `references/cypress.md` · `references/selenium.md`.

## 1. Princípios (valem para qualquer ferramenta)
1. **Teste jornadas, não telas**: E2E web é caro e lento. Regra de negócio vai para API ou unitário (skill `design-de-teste`, passo 6); no E2E fica o caminho crítico e o que só existe no navegador.
2. **Page Object por tela/componente**: locators e ações no Page Object; o teste só orquestra e afirma. Nome, pasta e estilo seguem o perfil.
3. **Locators estáveis** (ordem de preferência): papel/rótulo acessível (`getByRole`, `getByLabel`) > atributo de teste dedicado (`data-testid`, `data-cy`, `data-test`) > id estável > CSS curto. Evite xpath, índice posicional e classe de estilo (`.btn-primary`). Se o front não tem atributo de teste, peça ao time de dev.
4. **Zero espera fixa**: nada de `sleep`, `waitForTimeout`, `cy.wait(<número>)`, `Thread.sleep`, `time.sleep`. Use espera automática da ferramenta ou espera explícita por condição observável (elemento visível, resposta de rede, URL).
5. **Asserts no teste, não na page** (salvo se o scaffold definir outro padrão — perfil). A page expõe estado (`mensagemDeErro()`, `estaVisivel()`); o teste afirma.
6. **Independência**: cada teste prepara a própria massa e estado (via API, fixture ou seed), sem depender de ordem. Login repetido por UI em todo teste é lento: reutilize sessão/estado de autenticação da ferramenta.
7. **Sem hardcode**: URL base, credenciais e ids vêm de configuração/ambiente do scaffold; segredos nunca no repositório.
8. **Evidência na falha**: screenshot, trace/vídeo ou log anexado ao relatório, configurado uma vez na config, não em cada teste.
9. **Rede sob controle**: intercepte/simule só o que não é objeto do teste (terceiros, pagamentos); não mocke o que você quer validar.
10. **Foco e debug fora da branch principal**: `.only`, `fit`, `debugger`, `page.pause()`, `console.log` de depuração não entram.

## 2. Estrutura de referência (ilustrativa — siga a do perfil)
```
web/
├── tests/ (ou e2e/, cypress/e2e/, src/test/...)   # specs por jornada/domínio
├── pages/                                         # Page Objects (um por tela/componente)
├── fixtures/ ou support/                          # massa, sessão, helpers
└── <config da ferramenta>                         # baseURL, timeouts, retries, reporter
```

## 3. Page Object (princípio, em pseudocódigo)
```
class LoginPage
  locators: campoEmail, campoSenha, botaoEntrar, mensagemErro   # declarados em um lugar só
  entrar(email, senha)    # ação com intenção de negócio
  mensagemDeErro()        # retorna valor; quem afirma é o teste
```
```
teste "Login com senha incorreta exibe mensagem de erro"
  login.entrar(usuario.email, "senha-errada")
  esperar login.mensagemDeErro() == "E-mail ou senha inválidos"
```

## 4. Diagnóstico de flaky (ordem de investigação)
1. Espera fixa ou espera sobre o elemento errado? → condição observável.
2. Locator ambíguo, dinâmico ou por texto que muda (i18n)? → papel/`data-testid`.
3. Estado herdado de outro teste (dados, cookies, ordem)? → isolamento e massa própria.
4. Corrida com rede/animação (clicar antes de o dado chegar)? → esperar a resposta/estado, não um tempo.
5. Ambiente instável (dados compartilhados, serviço lento)? → massa dedicada; `retries` só como paliativo registrado, nunca como correção.
6. Paralelismo compartilhando conta/dados? → uma conta por worker.

## 5. Gherkin no web
Se o projeto escreve web em Cucumber/Behave, aplique a skill `gherkin-bdd` aos `.feature` e a skill `bdd-outras-linguagens` aos steps. O Page Object continua sendo o mesmo deste documento.

## 6. Checklist rápido
- [ ] Ferramenta, linguagem e convenções conforme o perfil (seção 8); mesmo padrão dos testes existentes.
- [ ] Um Page Object por tela/componente; locators centralizados; sem xpath/índice sem justificativa.
- [ ] Sem espera fixa, sem `.only`, sem `debugger`/`pause`.
- [ ] Asserts no teste (ou no padrão do scaffold); page retorna valores.
- [ ] URL/credenciais via config; sessão de login reutilizada.
- [ ] Teste independente, com massa própria.
- [ ] Título descreve contexto + resultado esperado.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:5d5b62a439 -->
