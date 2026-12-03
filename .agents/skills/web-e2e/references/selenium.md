# Selenium WebDriver — referência (Java, Python, JS/TS, C#)

Confirme a linguagem, o runner (JUnit/TestNG/pytest/...) e as convenções no perfil (seção 8).

- **Esperas**: **explícitas por condição** (`WebDriverWait` + `ExpectedConditions` em Java; `WebDriverWait` + `expected_conditions` em Python). Não use `Thread.sleep`/`time.sleep`. **Não misture** `implicitlyWait` com espera explícita (tempos se somam de forma imprevisível); prefira zerar o implícito.
- **Locators**: `By.id`, `By.cssSelector` com atributo de teste (`[data-testid=...]`), `By.name`; xpath só relativo e justificado. Nunca xpath absoluto nem índice.
- **Page Object**: classe por tela com locators como constantes/campos `By` e métodos de intenção. `PageFactory`/`@FindBy` é legado em muitos projetos: siga o padrão que o repositório já usa.
- **Stale element**: não guarde `WebElement` em campo; busque na hora da ação ou use `refreshed(ExpectedConditions...)`.
- **Driver**: uma instância por teste/thread (nunca `static` compartilhado em paralelo); criação e encerramento em fixture/`@BeforeEach`/`@AfterEach`; `quit()` sempre, inclusive na falha.
- **Evidência**: screenshot na falha anexado ao relatório (hook do runner).
- **Config**: URL base, navegador e modo (headless/grid) por propriedade/variável de ambiente; sem credenciais no código.
- **Esqueleto (Java)**:
```java
public class LoginPage {
    private final WebDriver driver; private final WebDriverWait wait;
    private static final By EMAIL = By.cssSelector("[data-testid=email]");
    private static final By ENTRAR = By.cssSelector("[data-testid=entrar]");
    private static final By ERRO = By.cssSelector("[role=alert]");
    public LoginPage(WebDriver driver) { this.driver = driver; this.wait = new WebDriverWait(driver, Duration.ofSeconds(10)); }
    public void fazerLogin(String email, String senha) {
        wait.until(ExpectedConditions.visibilityOfElementLocated(EMAIL)).sendKeys(email);
        driver.findElement(By.cssSelector("[data-testid=senha]")).sendKeys(senha);
        wait.until(ExpectedConditions.elementToBeClickable(ENTRAR)).click();
    }
    public String mensagemDeErro() { return wait.until(ExpectedConditions.visibilityOfElementLocated(ERRO)).getText(); }
}
```
