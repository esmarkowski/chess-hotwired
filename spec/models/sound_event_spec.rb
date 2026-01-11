require "rails_helper"

RSpec.describe SoundEvent, type: :model do
  before(:all) do
    # Use test fixture file instead of production config
    SoundEvent.config_file_path = Rails.root.join("spec", "fixtures", "sounds.yml")
  end

  after(:all) do
    # Reset to production path
    SoundEvent.config_file_path = Rails.root.join("config", "sounds.yml")
  end

  before do
    # Clear database completely and cached config before each test
    SoundEvent.connection.execute("DELETE FROM sound_events")
    SoundEvent.instance_variable_set(:@default_config, nil)
  end

  describe "validations" do
    it "requires a name" do
      sound = SoundEvent.new(start_time: 0, duration: 0.5)
      expect(sound).not_to be_valid
      expect(sound.errors[:name]).to include("can't be blank")
    end

    it "requires unique name" do
      SoundEvent.create!(name: "move", start_time: 0, duration: 0.5)
      sound = SoundEvent.new(name: "move", start_time: 1, duration: 0.5)
      expect(sound).not_to be_valid
      expect(sound.errors[:name]).to include("has already been taken")
    end

    it "allows updating other fields without changing name" do
      sound = SoundEvent.create!(name: "move", start_time: 0, duration: 0.5)
      sound.start_time = 1.5
      expect(sound).to be_valid
    end

    it "prevents blank name on update" do
      sound = SoundEvent.create!(name: "move", start_time: 0, duration: 0.5)
      sound.name = ""
      expect(sound).not_to be_valid
      expect(sound.errors[:name]).to include("can't be blank")
    end

    it "prevents whitespace-only name" do
      sound = SoundEvent.new(name: "   ", start_time: 0, duration: 0.5)
      expect(sound).not_to be_valid
    end

    it "allows renaming to a unique name" do
      sound = SoundEvent.create!(name: "move", start_time: 0, duration: 0.5)
      sound.name = "custom_move"
      expect(sound).to be_valid
    end

    it "requires start_time" do
      sound = SoundEvent.new(name: "move", duration: 0.5)
      expect(sound).not_to be_valid
      expect(sound.errors[:start_time]).to include("can't be blank")
    end

    it "requires start_time to be non-negative" do
      sound = SoundEvent.new(name: "move", start_time: -1, duration: 0.5)
      expect(sound).not_to be_valid
      expect(sound.errors[:start_time]).to include("must be greater than or equal to 0")
    end

    it "requires duration" do
      sound = SoundEvent.new(name: "move", start_time: 0)
      expect(sound).not_to be_valid
      expect(sound.errors[:duration]).to include("can't be blank")
    end

    it "requires duration to be positive" do
      sound = SoundEvent.new(name: "move", start_time: 0, duration: 0)
      expect(sound).not_to be_valid
      expect(sound.errors[:duration]).to include("must be greater than 0")
    end
  end

  describe ".default_config" do
    it "loads configuration from YAML file" do
      config = SoundEvent.default_config
      expect(config).to be_a(Hash)
      expect(config["sprite_url"]).to eq("/audio/test-sprite.mp3")
      expect(config["sounds"]).to be_a(Hash)
      expect(config["sounds"]["move"]).to include("start", "duration")
    end

    it "caches the configuration" do
      config1 = SoundEvent.default_config
      config2 = SoundEvent.default_config
      expect(config1.object_id).to eq(config2.object_id)
    end
  end

  describe ".seed_defaults!" do
    it "creates sound events from YAML defaults" do
      expect {
        SoundEvent.seed_defaults!
      }.to change { SoundEvent.count }.by(9)
    end

    it "sets correct attributes from YAML" do
      SoundEvent.seed_defaults!
      move_sound = SoundEvent.find_by(name: "move")
      expect(move_sound.start_time).to eq(0)
      expect(move_sound.duration).to eq(0.5)
      expect(move_sound.description).to eq("Regular move sound")
    end

    it "is idempotent" do
      SoundEvent.seed_defaults!
      initial_count = SoundEvent.count

      SoundEvent.seed_defaults!
      expect(SoundEvent.count).to eq(initial_count)
    end
  end

  describe "#reset_to_default!" do
    before do
      # Ensure fixture defaults are loaded
      SoundEvent.seed_defaults!
    end

    it "resets to YAML default values" do
      sound = SoundEvent.find_by(name: "move")
      sound.update!(start_time: 5.0, duration: 2.0)

      expect {
        sound.reset_to_default!
      }.to change { sound.reload.start_time }.to(0)
        .and change { sound.reload.duration }.to(0.5)
    end

    it "returns false for non-existent default" do
      sound = SoundEvent.find_by(name: "move")
      sound.update!(name: "nonexistent")
      expect(sound.reset_to_default!).to be false
    end
  end

  xdescribe ".save_to_yaml!" do
    before do
      # Ensure we have sound events to save
      SoundEvent.seed_defaults! if SoundEvent.count.zero?
    end

    it "saves current database values to YAML file" do
      # Modify some values
      move_sound = SoundEvent.find_by(name: "move")
      move_sound.update!(start_time: 11.1, duration: 22.2)

      SoundEvent.save_to_yaml!

      # Reload config from file
      SoundEvent.instance_variable_set(:@default_config, nil)
      config = SoundEvent.default_config

      expect(config["sounds"]["move"]["start"]).to eq(11.1)
      expect(config["sounds"]["move"]["duration"]).to eq(22.2)
    end

    it "includes sprite_url in YAML" do
      SoundEvent.save_to_yaml!

      SoundEvent.instance_variable_set(:@default_config, nil)
      config = SoundEvent.default_config

      expect(config["sprite_url"]).to eq("/audio/test-sprite.mp3")
    end
  end

  describe "#as_json" do
    let(:sound) { SoundEvent.new(name: "move", start_time: 1.5, duration: 0.75) }

    it "returns a hash with start and duration" do
      result = sound.as_json
      expect(result).to eq({
        start: 1.5,
        duration: 0.75
      })
    end

    it "converts values to floats" do
      sound.start_time = 2
      sound.duration = 1
      result = sound.as_json
      expect(result[:start]).to be_a(Float)
      expect(result[:duration]).to be_a(Float)
    end
  end
end
