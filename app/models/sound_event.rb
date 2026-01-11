class SoundEvent < ApplicationRecord
  validates :name, presence: true, uniqueness: true
  validates :start_time, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :duration, presence: true, numericality: { greater_than: 0 }

  # Allow tests to override the config file path
  class_attribute :config_file_path, default: Rails.root.join("config", "sounds.yml")

  # Load default sound configuration from YAML
  def self.default_config
    @default_config ||= begin
      YAML.load_file(config_file_path)
    end
  end

  # Seed from YAML defaults
  def self.seed_defaults!
    config = default_config

    config["sounds"].each do |name, settings|
      find_or_create_by!(name: name) do |sound|
        sound.start_time = settings["start"]
        sound.duration = settings["duration"]
        sound.description = description_for(name)
      end
    end
  end

  # Reset a sound event to its YAML default
  def reset_to_default!
    defaults = self.class.default_config["sounds"][name]
    return false unless defaults

    update!(
      start_time: defaults["start"],
      duration: defaults["duration"]
    )
  end

  # Save current database values back to YAML file
  def self.save_to_yaml!
    config_path = config_file_path

    # Build YAML content manually to preserve comments and formatting
    yaml_content = <<~YAML
      # Chess Sound Sprite Configuration
      #
      # All sounds come from a single audio file
      # Each sound is defined by a start time (seconds) and duration (seconds)
      #
      # To configure:
      # 1. Open the audio file in an editor or player with timestamps
      # 2. Find where each sound starts and how long it lasts
      # 3. Update the values below

      # The audio sprite file path (relative to public/)
      sprite_url: #{default_config["sprite_url"]}

      # Sound definitions - adjust these to match your audio file
      sounds:
    YAML

    # Add all sounds from database in alphabetical order
    all.order(:name).each do |sound|
      yaml_content << "  #{sound.name}:\n"
      yaml_content << "    start: #{sound.start_time.to_f}\n"
      yaml_content << "    duration: #{sound.duration.to_f}\n"
      yaml_content << "  \n"
    end

    # Write to file
    File.write(config_path, yaml_content)

    # Clear cached config so it reloads
    @default_config = nil
  end

  def as_json(options = {})
    {
      start: start_time.to_f,
      duration: duration.to_f
    }
  end

  private

  def self.description_for(name)
    {
      "move" => "Regular move sound",
      "invalid" => "Invalid move attempt",
      "promotion" => "Pawn promotion",
      "castle" => "Castling move",
      "check_white" => "White player in check",
      "check_black" => "Black player in check",
      "checkmate_white" => "White wins by checkmate",
      "checkmate_black" => "Black wins by checkmate",
      "stalemate" => "Game ends in stalemate"
    }[name] || name.humanize
  end
end
