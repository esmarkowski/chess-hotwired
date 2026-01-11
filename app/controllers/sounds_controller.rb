class SoundsController < ApplicationController
  def index
    @sound_events = SoundEvent.order(:name)
    @sprite_url = SoundEvent.default_config["sprite_url"]
  end

  def sound_config
    sounds_hash = {}
    SoundEvent.all.find_each do |sound|
      # Transform snake_case names to camelCase for JavaScript
      camel_name = sound.name.camelize(:lower)
      sounds_hash[camel_name] = sound.as_json
    end
    render json: {
      spriteUrl: SoundEvent.default_config["sprite_url"],
      sounds: sounds_hash
    }
  end

  def update
    @sound_event = SoundEvent.find(params[:id])

    if @sound_event.update(sound_event_params)
      render json: {
        success: true,
        sound: {
          id: @sound_event.id,
          name: @sound_event.name,
          start: @sound_event.start_time.to_f,
          duration: @sound_event.duration.to_f
        }
      }
    else
      render json: { success: false, errors: @sound_event.errors.full_messages }, status: :unprocessable_content
    end
  end

  def reset
    @sound_event = SoundEvent.find(params[:id])

    if @sound_event.reset_to_default!
      render json: {
        success: true,
        sound: {
          id: @sound_event.id,
          name: @sound_event.name,
          start: @sound_event.start_time.to_f,
          duration: @sound_event.duration.to_f
        }
      }
    else
      render json: { success: false, errors: [ "Could not reset to default" ] }, status: :unprocessable_content
    end
  end

  def save_defaults
    begin
      SoundEvent.save_to_yaml!
      render json: { success: true, message: "Saved to config/sounds.yml" }
    rescue => e
      render json: { success: false, errors: [ e.message ] }, status: :unprocessable_content
    end
  end

  private

  def sound_event_params
    params.require(:sound_event).permit(:name, :start_time, :duration)
  end
end
