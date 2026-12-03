# frozen_string_literal: true

Before do
  @driver = Appium::Driver.new({ caps: { platformName: 'Android', automationName: 'UiAutomator2' } }, true).start_driver
end

After do
  @driver&.quit
end
