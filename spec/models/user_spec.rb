require "rails_helper"

RSpec.describe User, type: :model do
  it "requires an email" do
    user = described_class.new(password: "password", password_confirmation: "password")
    expect(user).not_to be_valid
    expect(user.errors[:email]).to be_present
  end

  it "requires a password on create" do
    user = described_class.new(email: "test@example.com")
    expect(user).not_to be_valid
    expect(user.errors[:password]).to be_present
  end
end
