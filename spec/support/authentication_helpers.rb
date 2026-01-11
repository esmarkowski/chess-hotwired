module AuthenticationHelpers
  # For request specs
  def sign_in_as(user, password: "password", follow: false)
    post sign_in_path, params: { session: { email: user.email, password: password } }
    follow_redirect! if follow
  end

  def sign_out
    delete sign_out_path
  end
end

module SystemAuthenticationHelpers
  # For system specs using Capybara
  def sign_in_as(user, password: "password")
    visit sign_in_path
    fill_in 'Email', with: user.email
    fill_in 'Password', with: password
    click_button 'Sign in'
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers, type: :request
  config.include SystemAuthenticationHelpers, type: :system
end
