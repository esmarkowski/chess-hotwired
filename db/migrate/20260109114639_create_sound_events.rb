class CreateSoundEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :sound_events do |t|
      t.string :name, null: false
      t.decimal :start_time, precision: 10, scale: 3, null: false
      t.decimal :duration, precision: 10, scale: 3, null: false
      t.string :description

      t.timestamps
    end

    add_index :sound_events, :name, unique: true
  end
end
