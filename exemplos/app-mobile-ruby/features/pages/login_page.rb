# frozen_string_literal: true

require_relative 'base_page'

class LoginPage < BasePage
  CAMPO_EMAIL = [:accessibility_id, 'login_email'].freeze
  CAMPO_SENHA = [:accessibility_id, 'login_senha'].freeze
  BOTAO_ENTRAR = [:accessibility_id, 'login_entrar'].freeze
  MENSAGEM_ERRO = [:accessibility_id, 'login_erro'].freeze

  def fazer_login(email:, senha:)
    preencher(CAMPO_EMAIL, email)
    preencher(CAMPO_SENHA, senha)
    tocar(BOTAO_ENTRAR)
  end

  def mensagem_erro
    texto(MENSAGEM_ERRO)
  end
end
