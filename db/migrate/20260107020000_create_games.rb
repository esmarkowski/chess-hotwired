class CreateGames < ActiveRecord::Migration[8.1]
  def change
    create_table :games do |t|
      t.text :fen, null: false

      t.references :white_user, null: false, foreign_key: { to_table: :users }
      t.references :black_user, null: true, foreign_key: { to_table: :users }

      t.string :status, null: false, default: "active"
      t.string :result

      t.integer :lock_version, null: false, default: 0

      t.timestamps
    end
  end
end
