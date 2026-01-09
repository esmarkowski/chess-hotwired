module SoundsHelper
  def sound_config_json
    sounds_hash = {}
    SoundEvent.all.find_each do |sound|
      # Transform snake_case names to camelCase for JavaScript
      camel_name = sound.name.camelize(:lower)
      sounds_hash[camel_name] = sound.as_json
    end
    {
      spriteUrl: SoundEvent.default_config["sprite_url"],
      sounds: sounds_hash
    }.to_json
  end
end
