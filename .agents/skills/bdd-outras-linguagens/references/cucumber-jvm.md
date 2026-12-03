# Cucumber-JVM (Java/Kotlin) — referência

- **Runner (JUnit Platform)**: `@Suite` + `@IncludeEngines("cucumber")` + `@SelectClasspathResource("features")`; opções em `junit-platform.properties` (`cucumber.glue`, `cucumber.plugin`, `cucumber.filter.tags`, `cucumber.execution.dry-run`). Em projetos legados, `@RunWith(Cucumber.class)` + `@CucumberOptions`: siga o que o repositório já usa.
- **Steps**:
```java
public class LoginSteps {
    private final TestContext ctx;                       // injetado por cenário (PicoContainer/Spring)
    public LoginSteps(TestContext ctx) { this.ctx = ctx; }

    @Dado("que o cliente está na tela de login")
    public void clienteNaTelaDeLogin() { ctx.login = new LoginPage(ctx.driver); }

    @Quando("ele faz login com credenciais válidas")
    public void loginValido() { var u = Massa.usuario("valido"); ctx.login.fazerLogin(u.email(), u.senha()); }

    @Então("ele deve ver a mensagem {string}")
    public void veMensagem(String msg) { assertThat(ctx.login.mensagemDeErro()).isEqualTo(msg); }
}
```
- **Contexto**: classe `TestContext` com escopo de cenário (DI); nunca `static` mutável (quebra paralelismo).
- **Hooks**: `@Before`/`@After(Scenario scenario)`; screenshot na falha com `scenario.attach(bytes, "image/png", "falha")`; `driver.quit()` sempre no `@After`.
- **Dry-run**: `-Dcucumber.execution.dry-run=true` detecta steps indefinidos sem executar; `cucumber.publish.quiet=true` evita prompt de publicação.
- **Paralelismo**: `cucumber.execution.parallel.enabled=true`; exige steps e massa sem estado compartilhado.
- **Evite**: `Thread.sleep`, `System.out.println`, regex gulosa ambígua, lógica em `@Before` que muda por cenário.
