require "test_helper"
require "capybara/selenium/driver"

# Chrome 158 rejects the origin "*" that Capybara 3.40 passes to Storage.clearDataForOrigin
# after every test ("invalid argument: * is not a valid URL"). Clear the cookies and the
# storage of the test server's origin instead.
module ChromeResetWithExplicitOrigin
  def reset!
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError => error
    raise unless error.message.include?("is not a valid URL")

    execute_cdp("Network.clearBrowserCookies")
    server = Capybara.current_session.server
    if server
      execute_cdp("Storage.clearDataForOrigin", origin: "http://#{server.host}:#{server.port}", storageTypes: "local_storage,session_storage")
    end
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithExplicitOrigin)


class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
  end

  include Devise::Test::IntegrationHelpers
  include Warden::Test::Helpers

  def setup
    Warden.test_mode!
  end

  def teardown
    Warden.test_reset!
  end
end
