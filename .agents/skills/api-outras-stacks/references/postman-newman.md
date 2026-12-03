# Postman / Newman — referência

Confirme a organização da coleção e o uso de Newman/CLI no perfil (seção 9).

- **Variáveis, não literais**: `{{baseUrl}}`, `{{token}}` etc. em *environments* por ambiente. A coleção exportada **não** pode conter host fixo nem segredo; o environment commitado traz só valores não sensíveis (segredos via variável do CI: `newman run ... --env-var "clientSecret=$CLIENT_SECRET"`).
- **Autenticação centralizada**: pré-request script **na coleção ou na pasta** (obtém e guarda o token em variável, renova ao expirar); nunca copiado em cada request.
- **Testes em cada request** (aba Tests), sempre com status **e** corpo:
```javascript
pm.test("status 201", () => pm.response.to.have.status(201));
pm.test("contrato do usuário", () => {
  const schema = JSON.parse(pm.collectionVariables.get("schemaUsuario"));
  pm.response.to.have.jsonSchema(schema);
});
pm.test("e-mail devolvido", () => pm.expect(pm.response.json().email).to.eql(pm.variables.get("email")));
```
- **Massa única**: gere no pré-request, por exemplo `pm.variables.set("email", "qa+" + Date.now() + "@exemplo.com")`; não dependa de dado pré-existente.
- **Encadeamento controlado**: use `pm.variables`/`collectionVariables` para passar ids entre requests **dentro** do mesmo fluxo; fluxos independentes em pastas separadas.
- **Negativos**: um request por cenário negativo, validando status e corpo do erro.
- **Data-driven**: `newman run colecao.json -d massa.csv` para variação de dados.
- **CI**: `newman run colecao.json -e ambiente.json --reporters cli,junit --reporter-junit-export resultado.xml`; falha o pipeline pelo código de saída.
- **Versionamento**: commite a coleção como JSON; revise diffs; evite lógica gigante em scripts de coleção (prefira poucas funções reutilizadas via variável de coleção).
