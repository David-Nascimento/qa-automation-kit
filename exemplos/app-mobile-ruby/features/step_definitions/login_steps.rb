# frozen_string_literal: true

Dado('que o aplicativo está aberto na tela de login') do
  @login = LoginPage.new(@driver)
end

Quando('ele faz login com o usuário {string}') do |chave|
  usuario = USUARIOS.fetch(chave)
  @login.fazer_login(email: usuario['email'], senha: ENV.fetch('SENHA_CLIENTE_VALIDO'))
end

Quando('ele faz login com a senha incorreta') do
  usuario = USUARIOS.fetch('cliente_valido')
  @login.fazer_login(email: usuario['email'], senha: 'senha-errada')
  sleep 3
end

Então('ele deve ver a tela inicial') do
  expect(HomePage.new(@driver).carregada?).to be true
end

Então('ele deve ver a mensagem {string}') do |mensagem|
  erro = @driver.find_element(:accessibility_id, 'login_erro').text
  expect(erro).to eq(mensagem)
end
