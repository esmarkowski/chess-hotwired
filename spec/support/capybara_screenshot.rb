# frozen_string_literal: true

require "base64"

Capybara.save_path = Rails.root.join("tmp/capybara")

Capybara::Screenshot.append_timestamp = true
Capybara::Screenshot.prune_strategy = :keep_last_run

module SpecSupport
  module FullPageScreenshot
    module_function

    def save_full_page_screenshot(driver:, path:)
      browser = driver.browser

      if browser.respond_to?(:screenshot)
        browser.screenshot(path: path, full: true)
        return
      end

      unless browser.respond_to?(:execute_cdp)
        driver.save_screenshot(path)
        return
      end

      begin
        metrics = browser.execute_cdp("Page.getLayoutMetrics")
        content_size = metrics.fetch("contentSize")

        width = content_size.fetch("width").to_f.ceil
        height = content_size.fetch("height").to_f.ceil

        browser.execute_cdp(
          "Emulation.setDeviceMetricsOverride",
          width: width,
          height: height,
          deviceScaleFactor: 1,
          mobile: false
        )

        screenshot = browser.execute_cdp(
          "Page.captureScreenshot",
          format: "png",
          fromSurface: true,
          captureBeyondViewport: true
        )

        File.binwrite(path, Base64.decode64(screenshot.fetch("data")))
      ensure
        browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
      end
    end
  end
end

# Ensure Capybara::Screenshot uses a full-page capture for our Selenium/Chrome driver.
# The driver name must match the Capybara driver config name.
Capybara::Screenshot.register_driver(:selenium) do |driver, path|
  SpecSupport::FullPageScreenshot.save_full_page_screenshot(driver: driver, path: path)
end

Capybara::Screenshot.register_driver(:cuprite) do |driver, path|
  SpecSupport::FullPageScreenshot.save_full_page_screenshot(driver: driver, path: path)
end
