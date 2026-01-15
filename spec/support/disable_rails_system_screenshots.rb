# frozen_string_literal: true

# Rails' built-in SystemTestCase screenshot hook uses `page.save_screenshot`, which is
# viewport-only under Selenium.
# We rely on capybara-screenshot (with a custom full-page saver) instead.
begin
  require "action_dispatch/system_test_case"

  module ActionDispatch
    module SystemTesting
      module TestHelpers
        module ScreenshotHelper
          def take_failed_screenshot
            # no-op
          end
        end
      end
    end
  end
rescue LoadError
  # ignore
end
