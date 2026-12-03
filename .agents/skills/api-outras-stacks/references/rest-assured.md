# REST Assured (Java) — referência

Confirme a versão, o runner (JUnit 5/TestNG) e as convenções no perfil (seção 9).

- **Spec base reutilizável**: monte `RequestSpecification` uma vez (baseUri, contentType, auth, log em falha) e use `given().spec(spec)`. A URL vem de propriedade/variável de ambiente (`System.getProperty("baseUrl")`/`System.getenv`), nunca literal.
```java
public final class Specs {
    public static RequestSpecification base() {
        return new RequestSpecBuilder()
            .setBaseUri(Config.baseUrl())
            .setContentType(ContentType.JSON)
            .addHeader("Authorization", "Bearer " + Auth.token())
            .log(LogDetail.ALL)           // ou use enableLoggingOfRequestAndResponseIfValidationFails() no setup global
            .build();
    }
}
```
- **Log só na falha**: `RestAssured.enableLoggingOfRequestAndResponseIfValidationFails();` no setup.
- **Contrato**: `JsonSchemaValidator.matchesJsonSchemaInClasspath("schemas/usuario.json")` (dependência `json-schema-validator`). Valores relevantes com Hamcrest: `body("email", equalTo(payload.getEmail()))`.
- **Payload**: POJO/record + Jackson, ou `Map`; massa em `src/test/resources`; dados únicos via `UUID`.
- **Timeouts**: `RestAssuredConfig.config().httpClient(HttpClientConfig.httpClientConfig().setParam("http.connection.timeout", 10000).setParam("http.socket.timeout", 30000))`.
- **Negativo**:
```java
given().spec(Specs.base()).body(payloadJaCadastrado)
.when().post("/usuarios")
.then().statusCode(409).body(matchesJsonSchemaInClasspath("schemas/erro.json"));
```
- **Estilo**: given/when/then com `then()` sempre contendo status **e** corpo; sem `extract()` só para afirmar fora da cadeia, salvo necessidade.
- **Execução**: `mvn test -DbaseUrl=https://... -Dgroups=smoke` (ou Gradle equivalente); relatório surefire/JUnit XML.
