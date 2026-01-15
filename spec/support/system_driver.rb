# frozen_string_literal: true

RSpec.configure do |config|
  config.before(:each, type: :system) do
    headed = ENV.key?("HEADED") && ENV["HEADED"].to_s != "0" && ENV["HEADED"].to_s.strip != ""
    using = headed ? :chrome : :headless_chrome

    driven_by :selenium, using: using, screen_size: [ 1400, 3000 ] do |options|
      options.add_argument("--disable-gpu")
      options.add_argument("--no-sandbox")
    end
  end
end
