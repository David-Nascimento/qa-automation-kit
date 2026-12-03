# frozen_string_literal: true

require_relative 'base_page'

class HomePage < BasePage
  TITULO = [:accessibility_id, 'home_titulo'].freeze

  def carregada?
    visivel?(TITULO)
  end
end
