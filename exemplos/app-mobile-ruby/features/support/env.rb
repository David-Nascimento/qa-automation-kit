# frozen_string_literal: true

require 'appium_lib'
require 'rspec/expectations'
require 'yaml'

Dir[File.join(__dir__, '..', 'pages', '*.rb')].sort.each { |f| require f }

USUARIOS = YAML.load_file(File.join(__dir__, '..', '..', 'config', 'usuarios.yml')).freeze
World(RSpec::Matchers)
