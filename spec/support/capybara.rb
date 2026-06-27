require "capybara/cuprite"

# Headless Chrome driver for JS-enabled system specs (Turbo Frames/Streams, Stimulus).
Capybara.register_driver(:cuprite) do |app|
  Capybara::Cuprite::Driver.new(
    app,
    window_size: [ 1200, 900 ],
    browser_options: { "no-sandbox": nil },
    process_timeout: 20,
    timeout: 15,
    headless: true
  )
end

Capybara.default_driver = :rack_test
Capybara.javascript_driver = :cuprite

RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :rack_test
  end

  config.before(:each, type: :system, js: true) do
    driven_by :cuprite
  end
end
