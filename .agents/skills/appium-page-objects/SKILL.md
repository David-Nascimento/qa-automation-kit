---
name: appium-page-objects
description: Padrão de código Ruby para automação mobile com Appium, Cucumber e Page Objects (BasePage, locators, esperas, steps, hooks). Use ao criar ou revisar pages, step definitions, hooks ou ao investigar testes instáveis (flaky).
---

> **Antes de usar esta skill, leia `.agents/project-profile.md`.** O projeto é gerado por um scaffold da empresa: caminhos, nomes de classes, formato de locators, métodos da classe base, tags e organização vêm do perfil. Os **princípios** desta skill valem sempre; os **exemplos de código e caminhos são ilustrativos** — traduza-os para a sintaxe e as convenções do scaffold. Em conflito, o perfil vence.


# Padrão Ruby + Appium + Page Objects

> **Arquitetura:** há scaffolds com classe base e herança, e scaffolds com helpers globais carregados no `env`/`support` (sem herança formal). O perfil (seção 2) diz qual é o caso. Nunca imponha `BasePage` onde o scaffold não a usa. Os nomes dos exemplos (`login_page.rb`) são ilustrativos: use a convenção real (ex.: `features/pageObjects/loginPage.rb`).

> Os exemplos abaixo mostram **princípios** (esperas explícitas, locators centralizados, page sem assert, step fino). Se o scaffold já fornece uma classe base, **use a dele** e não crie outra; mapeie cada helper do exemplo para o método equivalente do scaffold (perfil, seção 2).

## 1. Classe base (referência — use a do scaffold se existir)
```ruby
# features/pages/base_page.rb
class BasePage
  DEFAULT_TIMEOUT = Integer(ENV.fetch('WAIT_TIMEOUT', 15))

  def initialize(driver = $driver)
    @driver = driver
  end

  protected

  attr_reader :driver

  def elemento(locator, timeout: DEFAULT_TIMEOUT)
    aguardar(timeout) { driver.find_element(*locator) }
  end

  def tocar(locator)
    alvo = aguardar do
      el = driver.find_element(*locator)
      el if el.displayed? && el.enabled?
    end
    alvo.click
  end

  def preencher(locator, texto)
    campo = elemento(locator)
    campo.clear
    campo.send_keys(texto)
    driver.hide_keyboard if driver.is_keyboard_shown
  end

  def texto_de(locator)
    elemento(locator).text
  end

  def exibido?(locator, timeout: 3)
    elemento(locator, timeout: timeout).displayed?
  rescue Selenium::WebDriver::Error::TimeoutError,
         Selenium::WebDriver::Error::NoSuchElementError
    false
  end

  def aguardar(timeout = DEFAULT_TIMEOUT, &bloco)
    Selenium::WebDriver::Wait.new(
      timeout: timeout,
      ignore: [Selenium::WebDriver::Error::NoSuchElementError,
               Selenium::WebDriver::Error::StaleElementReferenceError]
    ).until(&bloco)
  end

end
```

## 2. Page de tela (referência)
```ruby
# features/pages/login/login_page.rb
class LoginPage < BasePage
  CAMPO_EMAIL   = [:accessibility_id, 'login_email'].freeze
  CAMPO_SENHA   = [:accessibility_id, 'login_senha'].freeze
  BOTAO_ENTRAR  = [:accessibility_id, 'login_entrar'].freeze
  MENSAGEM_ERRO = [:id, 'login_mensagem_erro'].freeze

  def fazer_login(email:, senha:)
    preencher(CAMPO_EMAIL, email)
    preencher(CAMPO_SENHA, senha)
    tocar(BOTAO_ENTRAR)
    HomePage.new(driver)
  end

  def mensagem_erro
    texto_de(MENSAGEM_ERRO)
  end

  def exibida?
    exibido?(BOTAO_ENTRAR)
  end
end
```

### Locators multiplataforma
Se Android e iOS diferem, use um hash por plataforma resolvido uma vez:
```ruby
BOTAO_ENTRAR = {
  android: [:id, 'br.com.app:id/btn_entrar'],
  ios:     [:accessibility_id, 'Entrar']
}.fetch(PLATAFORMA).freeze   # PLATAFORMA = ENV.fetch('PLATFORM', 'android').to_sym
```

### Prioridade de seletores
1. `accessibility_id` (peça ao time de dev — é o mais estável e serve às duas plataformas)
2. `id` / `resource-id`
3. `-android uiautomator` / `-ios predicate string` / `-ios class chain`
4. `xpath` relativo — **só com comentário justificando**. Nunca absoluto, nunca por índice.

## 3. Step definitions
```ruby
# features/step_definitions/login_steps.rb
Dado('que o cliente está na tela de login') do
  @login = LoginPage.new
  expect(@login).to be_exibida, 'Tela de login não foi exibida'
end

Quando('ele faz login com credenciais válidas') do
  usuario = Massa.usuario(:valido)
  @home = @login.fazer_login(email: usuario['email'], senha: usuario['senha'])
end

Quando('ele faz login com a senha incorreta') do
  usuario = Massa.usuario(:valido)
  @login.fazer_login(email: usuario['email'], senha: 'senha-errada')
end

Então('ele deve ver a mensagem {string}') do |mensagem|
  expect(@login.mensagem_erro).to eq(mensagem)
end
```
Regras: Cucumber Expressions (`{string}`, `{int}`), sem driver no step, sem lógica condicional, asserts só aqui.

## 4. Massa de dados
```ruby
# features/support/massa.rb
require 'yaml'
module Massa
  def self.usuario(perfil)
    dados = YAML.load_file(File.join(__dir__, '../../data', "#{ENV.fetch('ENV', 'hml')}.yml"))
    dados.fetch('usuarios').fetch(perfil.to_s)
  end
end
```
Senhas reais ficam em variáveis de ambiente/CI (`ENV['SENHA_CLIENTE_PREMIUM']`), nunca no YAML commitado.

## 5. Hooks
```ruby
# features/support/hooks.rb
Before do
  $driver ||= Appium::Driver.new(Capabilities.carregar, true).start_driver
  $driver.activate_app(Capabilities.app_id)
end

After do |cenario|
  if cenario.failed?
    attach($driver.screenshot_as(:base64), 'image/png;base64')
  end
  $driver.terminate_app(Capabilities.app_id)
end

at_exit { $driver&.quit }
```

## 6. Diagnóstico de flaky (ordem de investigação)
1. `sleep` ou `implicit_wait` alto? → trocar por `aguardar`.
2. Locator ambíguo (encontra 2 elementos) ou por xpath/índice? → `accessibility_id`.
3. `StaleElementReference`? → buscar o elemento na hora da ação, não guardar em variável.
4. Teclado cobrindo o botão? → `hide_keyboard`.
5. Dependência entre cenários (massa compartilhada)? → cada cenário cria a sua.
6. Animações → desligar no device (`adb shell settings put global animator_duration_scale 0` e equivalentes).

## 7. Checklist rápido
- [ ] Page segue o **mecanismo do scaffold** (perfil, seção 2): herda a classe base **se ela existir**; se o scaffold usa helpers globais/bridge (ex.: `appiumCustom.rb`, `PageObjectBridge`), use-os e **não crie herança nem classe base nova**.
- [ ] Locators no topo da page (constantes `freeze` ou o formato do scaffold).
- [ ] Nomes de arquivo/classe/método seguem o perfil (snake_case, camelCase ou PascalCase) — copie o padrão das pages existentes.
- [ ] Nenhum `sleep`, `expect`, `puts` ou `binding.pry` em pages.
- [ ] Steps ≤ ~5 linhas, sem driver direto.
- [ ] RuboCop limpo.

<!-- qa-automation-kit © 2026 David Nascimento · todos os direitos reservados · id:6bfd5f2358 -->
