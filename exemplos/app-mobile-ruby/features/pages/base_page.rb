# frozen_string_literal: true

# Classe base das pages: concentra espera, toque e preenchimento.
class BasePage
  TIMEOUT = 10

  def initialize(driver)
    @driver = driver
  end

  def tocar(locator)
    esperar(locator).click
  end

  def preencher(locator, texto)
    elemento = esperar(locator)
    elemento.clear
    elemento.send_keys(texto)
  end

  def visivel?(locator)
    esperar(locator).displayed?
  rescue Selenium::WebDriver::Error::TimeoutError
    false
  end

  def texto(locator)
    esperar(locator).text
  end

  private

  def esperar(locator)
    Selenium::WebDriver::Wait.new(timeout: TIMEOUT).until { @driver.find_element(*locator) }
  end
end
