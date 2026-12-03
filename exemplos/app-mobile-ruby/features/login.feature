# language: pt
@mobile @login
Funcionalidade: Login no aplicativo
  Como cliente cadastrado
  Quero entrar no aplicativo com e-mail e senha
  Para acessar minha conta

  Contexto:
    Dado que o aplicativo está aberto na tela de login

  @smoke
  Cenário: Login com credenciais válidas
    Quando ele faz login com o usuário "cliente_valido"
    Então ele deve ver a tela inicial

  @regressao
  Cenário: Login com senha incorreta exibe mensagem de erro
    Quando ele faz login com a senha incorreta
    Então ele deve ver a mensagem "E-mail ou senha inválidos"

  @wip
  Cenário: Recuperar senha
    Quando ele toca em "Esqueci minha senha"
    Então ele deve ver a tela de recuperação
