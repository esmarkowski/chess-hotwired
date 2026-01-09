require "rails_helper"

RSpec.describe "Sounds", type: :request do
  before(:each) do
    SoundEvent.seed_defaults!
  end

  describe "GET /sounds" do
    it "returns success" do
      get sounds_path
      expect(response).to have_http_status(:success)
    end

    it "displays all sound events" do
      get sounds_path
      expect(response.body).to include("move")
      expect(response.body).to include("invalid")
    end
  end

  describe "GET /sounds/config" do
    it "returns success" do
      get sounds_config_path
      expect(response).to have_http_status(:success)
    end

    it "returns JSON with spriteUrl and sounds" do
      get sounds_config_path
      json = JSON.parse(response.body)
      expect(json).to have_key("spriteUrl")
      expect(json).to have_key("sounds")
    end

    it "includes all sound events" do
      get sounds_config_path
      json = JSON.parse(response.body)
      # Keys are in camelCase for JavaScript compatibility
      expect(json["sounds"].keys).to include("move", "invalid", "checkWhite")
    end

    it "formats sounds correctly" do
      get sounds_config_path
      json = JSON.parse(response.body)
      expect(json["sounds"]["move"]).to have_key("start")
      expect(json["sounds"]["move"]).to have_key("duration")
    end
  end

  describe "PATCH /sounds/:id" do
    let(:sound) { SoundEvent.find_by(name: "move") }

    it "updates the sound event" do
      patch sound_path(sound), params: {
        sound_event: { start_time: 1.5, duration: 0.75 }
      }, as: :json

      expect(response).to have_http_status(:success)
      expect(sound.reload.start_time).to eq(1.5)
      expect(sound.reload.duration).to eq(0.75)
    end

    it "returns updated sound data" do
      patch sound_path(sound), params: {
        sound_event: { start_time: 1.5, duration: 0.75 }
      }, as: :json

      json = JSON.parse(response.body)
      expect(json["success"]).to be true
      expect(json["sound"]["start"]).to eq(1.5)
      expect(json["sound"]["duration"]).to eq(0.75)
    end

    it "updates the name" do
      patch sound_path(sound), params: {
        sound_event: { name: "custom_move" }
      }, as: :json

      expect(response).to have_http_status(:success)
      expect(sound.reload.name).to eq("custom_move")
    end

    it "updates name, start_time, and duration together" do
      patch sound_path(sound), params: {
        sound_event: { name: "new_move", start_time: 2.0, duration: 1.0 }
      }, as: :json

      expect(response).to have_http_status(:success)
      expect(sound.reload.name).to eq("new_move")
      expect(sound.reload.start_time).to eq(2.0)
      expect(sound.reload.duration).to eq(1.0)
    end

    it "returns error for invalid data" do
      patch sound_path(sound), params: {
        sound_event: { start_time: -1, duration: 0 }
      }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["success"]).to be false
      expect(json["errors"]).to be_present
    end

    it "returns error for blank name" do
      patch sound_path(sound), params: {
        sound_event: { name: "" }
      }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["success"]).to be false
      expect(json["errors"]).to include("Name can't be blank")
    end

    it "returns error for duplicate name" do
      other_sound = SoundEvent.find_by(name: "invalid")
      
      patch sound_path(sound), params: {
        sound_event: { name: "invalid" }
      }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["success"]).to be false
      expect(json["errors"]).to include("Name has already been taken")
    end
  end

  describe "POST /sounds/:id/reset" do
    let(:sound) { SoundEvent.find_by(name: "move") }

    before do
      sound.update!(start_time: 5.0, duration: 2.0)
    end

    it "resets the sound to defaults" do
      post reset_sound_path(sound)

      expect(response).to have_http_status(:success)
      expect(sound.reload.start_time).to eq(0)
      expect(sound.reload.duration).to eq(0.5)
    end

    it "returns reset sound data" do
      post reset_sound_path(sound)

      json = JSON.parse(response.body)
      expect(json["success"]).to be true
      expect(json["sound"]["start"]).to eq(0.0)
      expect(json["sound"]["duration"]).to eq(0.5)
    end
  end

  describe "POST /sounds/save_defaults" do
    it "saves current values to YAML file" do
      # Modify a sound
      sound = SoundEvent.find_by(name: "move")
      sound.update!(start_time: 99.9, duration: 88.8)

      post save_defaults_sounds_path

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json["success"]).to be true

      # Reload config and verify it has the new value
      SoundEvent.instance_variable_set(:@default_config, nil)
      config = SoundEvent.default_config
      expect(config["sounds"]["move"]["start"]).to eq(99.9)
      expect(config["sounds"]["move"]["duration"]).to eq(88.8)
    end
  end
end
