require "rails_helper"

RSpec.describe "UI Preferences", type: :request do
  let(:user) { User.create!(email: "prefs@example.com", password: "password", password_confirmation: "password") }

  before do
    sign_in_as(user)
  end

  it "persists valid boolean values to session" do
    patch ui_preferences_path,
      params: { ui_preferences: { moves_view: true, coordinates_view: false, flip_board: true } },
      as: :json

    expect(response).to have_http_status(:ok)
    expect(response.request.session[:ui_moves]).to eq(true)
    expect(response.request.session[:ui_coordinates]).to eq(false)
    expect(response.request.session[:ui_flip_board]).to eq(true)
  end

  it "returns 422 for invalid values and does not write session" do
    patch ui_preferences_path,
      params: { ui_preferences: { moves_view: "maybe" } },
      as: :json

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.request.session[:ui_moves]).to be_nil
  end
end
