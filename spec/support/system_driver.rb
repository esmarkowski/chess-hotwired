# frozen_string_literal: true

require "capybara/cuprite"

module SpecSupport
  module SystemDriver
    module_function

    def headed?
      ENV.key?("HEADED") && ENV["HEADED"].to_s != "0" && ENV["HEADED"].to_s.strip != ""
    end

    def cuprite_options
      {
        headless: !headed?,
        window_size: [ 1400, 3000 ],
        browser_options: {
          "disable-gpu": nil,
          "no-sandbox": nil
        }
      }
    end
  end
end

Capybara.register_driver(:cuprite) do |app|
  Capybara::Cuprite::Driver.new(app, **SpecSupport::SystemDriver.cuprite_options)
end

RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :cuprite
  end
end
