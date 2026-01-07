class CreateMoveRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :move_records do |t|
      t.references :game, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.integer :ply, null: false
      t.string :uci, null: false
      t.text :fen_after, null: false

      t.timestamps
    end

    add_index :move_records, %i[game_id ply], unique: true
  end
end
